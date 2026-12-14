import Foundation
import Metal
import Studio
import Synchronization

struct FrameFormat: Sendable {
    let width: Int
    let hdr: Bool
    let metered: Bool

    var height: Int { width * 9 / 16 }
    var pixels: Int { width * height }
    var surfaceBytes: Int { pixels * 8 }
    var outputBytes: Int { pixels * 6 }
    var sampleCapacity: Int { Edit.sampleCapacity(width: width) }

    static let tile = MTLSize(width: 16, height: 16, depth: 1)
    var grid: MTLSize { MTLSize(width: width, height: height, depth: 1) }

    var tileCount: Int {
        let tile = Self.tile
        let columns = (width + tile.width - 1) / tile.width
        let rows = (height + tile.height - 1) / tile.height

        return columns * rows
    }
}

struct Reading: Sendable {
    let peak: Double
    let average: Double
}

// Build the colour kernel once, then share its immutable state. Each worker
// owns all writable memory, including the allocator and command buffer.
struct GradingPipeline: Sendable {
    let device: any MTLDevice
    let state: any MTLComputePipelineState
    let queue: any MTL4CommandQueue
    let format: FrameFormat

    init(_ source: URL, _ format: FrameFormat) throws {
        guard let device = MTLCreateSystemDefaultDevice(), device.supportsFamily(.metal4)
        else { throw RenderError("Rendering requires a Metal 4 device.") }
        let compiler = try device.makeCompiler(descriptor: MTL4CompilerDescriptor())
        let library = MTL4LibraryDescriptor()
        let options = MTLCompileOptions()
        options.languageVersion = .version4_1
        options.mathMode = .safe
        library.source = try String(contentsOf: source, encoding: .utf8)
        library.options = options
        let function = MTL4LibraryFunctionDescriptor()
        function.library = try compiler.makeLibrary(descriptor: library)
        function.name = "grade"
        let descriptor = MTL4ComputePipelineDescriptor()
        descriptor.computeFunctionDescriptor = function
        let pipeline = try compiler.makeComputePipelineState(descriptor: descriptor)
        let tile = FrameFormat.tile
        guard pipeline.threadExecutionWidth == 32,
            pipeline.maxTotalThreadsPerThreadgroup >= tile.width * tile.height
        else { throw RenderError("The light meter requires eight 32-lane SIMD groups.") }
        guard let queue = device.makeMTL4CommandQueue() else { throw RenderError("No Metal 4 queue.") }
        self.queue = queue
        self.device = device
        self.state = pipeline
        self.format = format
    }
}

// One argument table is bound to the worker's buffers for their lifetime.
final class ColorGrader {
    // Same order and layout as Exposure in Grade.metal.
    private typealias Exposure = InlineArray<4, UInt32>

    private final class Feedback: Sendable {
        let ready = DispatchSemaphore(value: 0)
        let issue = Mutex<String?>(nil)
    }

    private let pipeline: GradingPipeline
    private let feedback = Feedback()
    private let residency: any MTLResidencySet
    private let allocator: any MTL4CommandAllocator
    private let commandBuffer: any MTL4CommandBuffer
    private let arguments: any MTL4ArgumentTable
    let input: any MTLBuffer
    private let output, meter, exposure: any MTLBuffer

    init(_ pipeline: GradingPipeline) throws {
        self.pipeline = pipeline
        let device = pipeline.device
        let format = pipeline.format
        guard let allocator = device.makeCommandAllocator(),
            let buffer = device.makeCommandBuffer()
        else { throw RenderError("Could not allocate a Metal 4 command buffer.") }
        self.allocator = allocator
        commandBuffer = buffer
        let descriptor = MTL4ArgumentTableDescriptor()
        descriptor.maxBufferBindCount = 4
        let arguments = try device.makeArgumentTable(descriptor: descriptor)
        self.arguments = arguments
        let residency = try device.makeResidencySet(descriptor: MTLResidencySetDescriptor())
        self.residency = residency

        func acquire(_ index: Int, _ length: Int) throws -> any MTLBuffer {
            guard let buffer = device.makeBuffer(length: length, options: .storageModeShared)
            else { throw RenderError("Could not allocate \(length) bytes of unified memory.") }
            residency.addAllocation(buffer)
            arguments.setAddress(buffer.gpuAddress, index: index)
            return buffer
        }
        input = try acquire(0, format.surfaceBytes * format.sampleCapacity)
        output = try acquire(1, format.outputBytes)
        let tiles = format.metered ? format.tileCount : 1
        meter = try acquire(2, tiles * MemoryLayout<SIMD2<Float>>.stride)
        exposure = try acquire(3, MemoryLayout<Exposure>.stride)
        residency.commit()
    }

    func finish(frame: Int, taps: Int) throws -> Reading? {
        let format = pipeline.format
        let parameters: Exposure = [
            UInt32(frame), UInt32(taps),
            format.hdr ? 1 : 0, format.metered ? 1 : 0,
        ]
        exposure.contents().storeBytes(of: parameters, as: Exposure.self)

        allocator.reset()
        commandBuffer.beginCommandBuffer(allocator: allocator)
        commandBuffer.useResidencySet(residency)
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            throw RenderError("No compute encoder.")
        }
        encoder.setComputePipelineState(pipeline.state)
        encoder.setArgumentTable(arguments)
        encoder.dispatchThreads(threadsPerGrid: format.grid, threadsPerThreadgroup: FrameFormat.tile)
        encoder.endEncoding()
        commandBuffer.endCommandBuffer()

        // The queue consumes the handler at submission. Install one per
        // commit and reuse the semaphore only after this worker has waited.
        let options = MTL4CommitOptions()
        options.addFeedbackHandler { [feedback] result in
            if let issue = result.error { feedback.issue.withLock { $0 = issue.localizedDescription } }
            feedback.ready.signal()
        }
        pipeline.queue.commit([commandBuffer], options: options)
        feedback.ready.wait()
        if let summary = feedback.issue.withLock({ $0 }) {
            throw RenderError("Frame \(frame) failed. \(summary)")
        }
        return format.metered ? try reading(for: frame) : nil
    }

    private func reading(for frame: Int) throws -> Reading {
        let format = pipeline.format
        let levels = meter.contents().bindMemory(to: SIMD2<Float>.self, capacity: format.tileCount)
        var peak: Float = 0
        var total = 0.0

        for tile in UnsafeBufferPointer(start: levels, count: format.tileCount) {
            peak = max(peak, tile.x)
            total += Double(tile.y)
        }
        guard total.isFinite else { throw RenderError("Invalid light level at \(frame).") }
        return Reading(peak: Double(peak), average: total / Double(format.pixels))
    }

    func write() throws {
        // FileHandle completes the write before this slot can be reused.
        try FileHandle.standardOutput.write(
            contentsOf: UnsafeRawBufferPointer(start: output.contents(), count: pipeline.format.outputBytes))
    }
}
