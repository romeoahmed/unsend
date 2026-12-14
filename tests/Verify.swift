import Foundation
import Studio

struct CheckFailed: Error, CustomStringConvertible {
    let description: String
}

func expect(_ ok: Bool, _ message: String, file: String = #fileID, line: Int = #line) throws {
    guard ok else { throw CheckFailed(description: "\(file):\(line) \(message)") }
}

@main struct Verify {
    static func main() {
        do {
            guard CommandLine.arguments.count == 4 else {
                throw CheckFailed(description: "Expected verify MODEL EQUATIONS SUBTITLES")
            }
            let files = CommandLine.arguments.dropFirst().map { URL(filePath: $0) }
            try timing()
            try models()
            try signal()
            try lyrics(files[2])
            let artwork = try Artwork(.study, model: files[0], song: nil, frames: 0..<1)
            _ = try artwork.painter(files[1])
        } catch {
            FileHandle.standardError.write(Data("\(error)\n".utf8))
            exit(EXIT_FAILURE)
        }
    }

    static func timing() throws {
        try expect(
            AudioAnalysis.sampleRate.isMultiple(of: Edit.fps)
                && AudioAnalysis.sampleCount == Edit.frameCount * (AudioAnalysis.sampleRate / Edit.fps),
            "Sound and picture lengths")

        let shots = Edit.shots
        let names = shots.compactMap(\.chapter)
        try expect(!names.isEmpty && names.count == Set(names).count, "Chapter names")
        try expect(shots.first?.start == 0, "Missing opening shot")
        let ends = shots.dropFirst().map(\.start) + [Score.length]
        for (shot, next) in zip(shots, ends) {
            try expect(shot.start < next, "Out-of-order edit at \(shot.start)")
            let first = Edit.firstFrame(at: shot.start)
            if let post = shot.wipe {
                try expect(post.width > abs(post.slant), "Exposed join at \(shot.start)")
                try expect(Edit.samples(first, 1920).count == 3, "Closed shutter in wipe at \(first)")
            } else {
                for frame in [first - 1, first] where frame >= 0 {
                    let taps = Edit.samples(frame, 1920)
                    try expect(
                        taps.allSatisfy { ($0 < shot.start) == (frame < first) },
                        "Exposure crossed a cut at frame \(frame)")
                }
            }
        }
    }

    static func signal() throws {
        var samples = [Float](repeating: 0, count: AudioAnalysis.excerptLength)
        let center = 160 * AudioAnalysis.sampleRate - AudioAnalysis.firstSample
        for i in -4096...4096 {
            samples[center + i] =
                0.6 * Float(cos(2 * Double.pi * 1000 * Double(i) / Double(AudioAnalysis.sampleRate)))
        }

        let track = try AudioAnalysis(samples: samples)
        try expect(abs(track.sample(160) - 0.6) < 1e-5 && track.sample(Score.length) == 0, "Sample clock")
        let silence = track.spectrum(159)
        try expect(silence.indices.allSatisfy { silence[$0] == 0 }, "The tone leaked into silence")
        let tone = track.spectrum(160)
        let bin = Int(log(1000.0 / 35) / log(16000.0 / 35) * Double(AudioAnalysis.bins))
        try expect(
            tone[bin] > 0.88 && tone.indices.allSatisfy { tone[$0] <= tone[bin] },
            "Wrong spectral bin for 1 kHz")
    }
}
