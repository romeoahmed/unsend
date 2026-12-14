import AVFAudio
import Accelerate
import Foundation

/// The waveform and spectral history share one mono excerpt of the original recording.
/// All time arguments use the full song's clock, including on a partial render.
package struct AudioAnalysis: Sendable {
    package typealias Spectrum = InlineArray<64, Double>

    enum Fault: Error { case missingMusic, wrongFormat, shortRead, fftSetup }

    package static let sampleRate = 48_000
    package static let sampleCount = Int(Score.length * Double(sampleRate))
    package static let bins = Spectrum.count

    // The tunnel looks back in time. Give it a lead-in and keep half a
    // window on each side so every transform is centred on its cue.
    private static let passage = 156..<185
    private static let logSize = 12
    private static let windowSize = 1 << logSize
    private static let windowsPerSecond = 120
    private static let hop = sampleRate / windowsPerSecond
    private static let windowCount = passage.count * windowsPerSecond
    package static let firstSample = passage.lowerBound * sampleRate - windowSize / 2
    package static let excerptLength = (windowCount - 1) * hop + windowSize

    private let mono: [Float]
    private let bands: [Float]

    init(song: URL?, frames: Range<Int>) throws {
        // Include the whole outgoing wipe. Starting a render in the middle of
        // it must use the same spectral history as a render from frame zero.
        let first = Edit.firstFrame(at: Refrain.listening[0])
        let end = Self.passage.upperBound * Edit.fps
        guard frames.overlaps(first..<end) else {
            try self.init(samples: [])
            return
        }
        guard let song else { throw Fault.missingMusic }
        try self.init(samples: Self.readExcerpt(song))
    }

    private static func readExcerpt(_ song: URL) throws -> [Float] {
        let file = try AVAudioFile(forReading: song, commonFormat: .pcmFormatFloat32, interleaved: false)
        let format = file.processingFormat
        guard file.length == sampleCount, format.channelCount == 2, format.sampleRate == Double(sampleRate),
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(excerptLength))
        else { throw Fault.wrongFormat }

        file.framePosition = AVAudioFramePosition(firstSample)
        try file.read(into: buffer)
        guard buffer.frameLength == buffer.frameCapacity, let channels = buffer.floatChannelData
        else { throw Fault.shortRead }

        return withExtendedLifetime(buffer) {
            let left = UnsafeBufferPointer(start: channels[0], count: excerptLength)
            let right = UnsafeBufferPointer(start: channels[1], count: excerptLength)
            return vDSP.linearInterpolate(left, right, using: 0.5)
        }
    }

    package init(samples: [Float]) throws {
        guard samples.isEmpty || samples.count == Self.excerptLength else { throw Fault.shortRead }
        mono = samples
        bands = samples.isEmpty ? [] : try Self.analyze(samples)
    }

    private static func analyze(_ input: [Float]) throws -> [Float] {
        let n = windowSize
        let half = n / 2
        guard let fft = vDSP.FFT(log2n: vDSP_Length(logSize), radix: .radix2, ofType: DSPSplitComplex.self)
        else { throw Fault.fftSetup }
        let window: [Float] = vDSP.window(
            ofType: Float.self, usingSequence: .hanningDenormalized,
            count: n, isHalfWindow: false)

        // Bass bands can be narrower than one FFT bin. Include the nearest
        // bin in both bands when their lower edges round to the same index.
        let edges = (0...bins).map { i in
            let frequency = 35 * pow(16000.0 / 35, Double(i) / Double(bins))
            return Int((frequency * Double(n) / Double(sampleRate)).rounded())
        }
        let ranges = zip(edges, edges.dropFirst()).map { $0..<max($0 + 1, $1) }
        let reference = 20 * log10(Float(half))
        var power = [Float](repeating: 0, count: half)
        var result = [Float](repeating: 0, count: windowCount * bins)

        // A real FFT separates even and odd samples. Reserve the back half
        // of each plane for the result and reuse both planes for every hop.
        func transform(
            _ signal: UnsafePointer<Float>, _ weights: UnsafePointer<Float>,
            _ even: UnsafeMutablePointer<Float>, _ odd: UnsafeMutablePointer<Float>
        ) {
            let wave = DSPSplitComplex(realp: even, imagp: odd)
            var spectrum = DSPSplitComplex(realp: even + half, imagp: odd + half)
            for i in 0..<windowCount {
                let start = signal + i * hop
                vDSP_vmul(start, 2, weights, 2, wave.realp, 1, vDSP_Length(half))
                vDSP_vmul(start + 1, 2, weights + 1, 2, wave.imagp, 1, vDSP_Length(half))
                fft.forward(input: wave, output: &spectrum)
                vDSP.squareMagnitudes(spectrum, result: &power)

                for (band, range) in ranges.enumerated() {
                    let peak = vDSP.maximum(power[range])
                    let db = 10 * log10(max(peak, 1e-8)) - reference
                    result[i * bins + band] = min(1, max(0, (db + 65) / 61))
                }
            }
        }

        var even = [Float](repeating: 0, count: n)
        var odd = [Float](repeating: 0, count: n)
        transform(input, window, &even, &odd)
        return result
    }

    package func spectrum(_ time: Double) -> Spectrum {
        let phase = (time - Double(Self.passage.lowerBound)) * Double(Self.windowsPerSecond)
        guard !bands.isEmpty, phase >= 0, phase < Double(Self.windowCount) else {
            return Spectrum(repeating: 0)
        }
        let lower = Int(phase)
        let upper = min(Self.windowCount - 1, lower + 1)
        let amount = phase - Double(lower)
        return Spectrum { bin in
            let a = bands[lower * Self.bins + bin]
            let b = bands[upper * Self.bins + bin]
            return mix(Double(a), Double(b), amount)
        }
    }

    package func sample(_ time: Double) -> Double {
        let index = Int((time * Double(Self.sampleRate)).rounded()) - Self.firstSample
        return mono.indices.contains(index) ? Double(mono[index]) : 0
    }
}
