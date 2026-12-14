import CoreGraphics
import Foundation
import Metal
import Studio
import Synchronization

// One worker owns its Core Graphics surfaces, font cache, PDF reader and GPU buffers.
private struct RenderWorker {
    let grader: ColorGrader
    let surfaces: [CGContext]
    let width: Int
    let paint: Artwork.Painter

    init(_ renderer: Renderer) throws {
        let format = renderer.request.format
        let grader = try ColorGrader(renderer.pipeline)
        paint = try renderer.artwork.painter(renderer.request.equations)
        let info =
            CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder16Little.rawValue
            | CGImageAlphaInfo.premultipliedLast.rawValue
        let surfaces = try (0..<format.sampleCapacity).map { i in
            let address = grader.input.contents().advanced(by: i * format.surfaceBytes)
            guard
                let context = CGContext(
                    data: address, width: format.width, height: format.height, bitsPerComponent: 16,
                    bytesPerRow: format.width * 8, space: Artwork.space, bitmapInfo: info)
            else { throw RenderError("Could not allocate a half-float drawing surface.") }
            context.setAllowsFontSmoothing(false)
            context.setAllowsFontSubpixelPositioning(true)
            context.translateBy(x: 0, y: Double(format.height))
            context.scaleBy(x: Double(format.width) / 1920, y: -Double(format.height) / 1080)
            return context
        }
        width = format.width
        self.grader = grader
        self.surfaces = surfaces
    }

    func expose(_ frame: Int) throws -> Reading? {
        let samples = Edit.samples(frame, width)
        for (page, t) in zip(surfaces, samples) {
            paint(page, t)
            page.flush()
        }
        return try grader.finish(frame: frame, taps: samples.count)
    }
}

// Round-robin output provides back pressure. No frame can be recycled
// before the pipe has consumed it, regardless of how slow the codec gets.
final class Renderer: Sendable {
    private let failure = Mutex<(any Error)?>(nil)
    private let turns: [DispatchSemaphore]
    private let meter: FileHandle?
    private let start = ContinuousClock.now
    let request: RenderRequest
    let artwork: Artwork
    let pipeline: GradingPipeline

    init(_ request: RenderRequest) throws {
        self.request = request
        artwork = try Artwork(
            request.subject, model: request.model, song: request.song, frames: request.frames)
        pipeline = try GradingPipeline(request.shader, request.format)

        // A partial last round can end on any worker. With zero baselines,
        // releasing the array never requires the turn to be back at worker 0.
        turns = (0..<request.workers).map { _ in DispatchSemaphore(value: 0) }
        if let file = request.meterURL {
            // Meter paths belong to one invocation, including partial renders.
            let fd = open(file.path, O_WRONLY | O_CREAT | O_EXCL, S_IRUSR | S_IWUSR)
            guard fd >= 0 else { throw RenderError("Cannot create meter \(file.lastPathComponent).") }
            let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            try handle.write(contentsOf: Data("frame,peak,average\n".utf8))
            meter = handle
        } else {
            meter = nil
        }
    }

    private func cancel(_ error: any Error) {
        failure.withLock { if $0 == nil { $0 = error } }

        // Release workers already waiting to write. Keep the original error.
        for semaphore in turns { semaphore.signal() }
    }

    // Only the worker holding the next output slot can advance the meter
    // or the progress counter. Frame numbers are absolute, even for excerpts.
    private func record(_ reading: Reading?, frame: Int) throws {
        if let meter, let reading {
            let line = "\(frame),\(reading.peak),\(reading.average)\n"
            try meter.write(contentsOf: Data(line.utf8))
        }

        let done = frame + 1 - request.frames.lowerBound
        let total = request.frames.count
        guard done.isMultiple(of: 4 * Edit.fps) || done == total else { return }
        let fps = Double(done) / (start.duration(to: .now) / .seconds(1))
        let left = Double(total - done) / (fps * 60)
        report(String(format: "%d/%d   %.2f fps   %.1f min left", done, total, fps, left))
    }

    private func renderFrames(worker index: Int) {
        do {
            let worker = try RenderWorker(self)
            let frames = request.frames
            let next = turns[(index + 1) % turns.count]
            for frame in stride(from: frames.lowerBound + index, to: frames.upperBound, by: turns.count) {
                let reading = try autoreleasepool { try worker.expose(frame) }

                turns[index].wait()
                guard failure.withLock({ $0 == nil }) else { return }
                try worker.grader.write()
                try record(reading, frame: frame)
                next.signal()
            }
        } catch {
            cancel(error)
        }
    }

    func render() throws {
        let group = DispatchGroup()
        let pool = DispatchQueue.global(qos: .userInitiated)
        turns[0].signal()
        for i in turns.indices {
            pool.async(group: group) { self.renderFrames(worker: i) }
        }
        group.wait()
        if let error = failure.withLock({ $0 }) { throw error }
        try meter?.close()
    }
}
