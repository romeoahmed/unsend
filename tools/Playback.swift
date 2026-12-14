import AVFoundation
import CoreVideo
import Foundation

// Sample the same chapters through the macOS playback stack. FFmpeg performs
// the full decode separately in tools/publish.py.
private struct PlaybackError: Error, CustomStringConvertible {
    let description: String

    init(_ why: String) { description = why }
}

@main struct Playback {
    static func main() async {
        do {
            let args = CommandLine.arguments
            guard args.count == 6, ["hdr", "sdr"].contains(args[1]), let fps = Int32(args[3]),
                let frames = Int64(args[4]), let chapters = Int(args[5])
            else {
                throw PlaybackError("Expected playback hdr|sdr MOVIE FPS FRAMES CHAPTERS")
            }
            let file = URL(filePath: args[2])
            try await screen(file, hdr: args[1] == "hdr", fps: fps, frames: frames, chapters: chapters)
        } catch {
            FileHandle.standardError.write(Data("Native playback failed. \(error)\n".utf8))
            exit(EXIT_FAILURE)
        }
    }

    static func screen(_ file: URL, hdr: Bool, fps: Int32, frames: Int64, chapters: Int) async throws {
        let asset = AVURLAsset(url: file)
        let (duration, playable, locales) = try await asset.load(
            .duration, .isPlayable, .availableChapterLocales)
        guard playable, let locale = locales.first,
            let video = try await asset.loadTracks(withMediaType: .video).first,
            let audio = try await asset.loadTracks(withMediaType: .audio).first
        else {
            throw PlaybackError("Missing track, chapter locale or decoder for \(file.lastPathComponent)")
        }

        // A 48 kHz movie timebase can report a nominal 60.000004 fps.
        // Compare rational media times. The packet test also verifies every interval.
        let (interval, traits, time) = try await video.load(
            .minFrameDuration, .mediaCharacteristics, .timeRange)
        let audioTime = try await audio.load(.timeRange)
        guard traits.contains(.containsHDRVideo) == hdr,
            interval == CMTime(value: 1, timescale: fps),
            duration == CMTime(value: frames, timescale: fps), time.start == .zero, time.duration == duration,
            audioTime.start == .zero, audioTime.duration == duration
        else {
            throw PlaybackError(
                "Unexpected native format for \(file.lastPathComponent). Interval \(interval), "
                    + "duration \(duration), video \(time), audio \(audioTime), traits \(traits).")
        }

        let groups = try await asset.loadChapterMetadataGroups(withTitleLocale: locale)
        guard groups.count == chapters else { throw PlaybackError("Missing chapter starts") }

        let format =
            hdr
            ? kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange
            : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange
        let last = duration - interval
        for stamp in groups.map(\.timeRange.start) + [last] {
            let reader = try AVAssetReader(asset: asset)
            defer { reader.cancelReading() }
            reader.timeRange = CMTimeRange(start: stamp, duration: interval)
            let output = AVAssetReaderTrackOutput(
                track: video, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: format])
            let stream = reader.outputProvider(for: output)
            try reader.start()
            guard let frame = try await stream.next(), frame.presentationTimeStamp == stamp,
                case .pixelBuffer(let pixels) = frame.content
            else { throw PlaybackError("No video at \(stamp.seconds) s") }
            guard pixels.pixelFormatType.rawValue == format,
                pixels.attachments.transferFunction == (hdr ? .smpte_ST_2084_PQ : .itu_R_709_2),
                pixels.attachments.colorPrimaries == (hdr ? .itu_R_2020 : .itu_R_709_2)
            else { throw PlaybackError("Incorrect colour attachments at \(stamp.seconds) s") }

            if stamp == last { try checkFade(pixels, hdr: hdr) }
        }
        print("AVFoundation verified \(file.lastPathComponent), all chapter seeks and the last frame.")
    }

    // Sample the closing hold in video range. The x420 format carries
    // ten bits of luma in the high bits of each 16-bit word.
    private static func checkFade(_ pixels: CVReadOnlyPixelBuffer, hdr: Bool) throws {
        try pixels.accessUnsafeRawPlaneBytes { planes in
            let (layout, luma) = planes[0]
            for y in stride(from: 0, to: layout.size.height, by: 8) {
                let row = y * layout.bytesPerRow
                for x in stride(from: 0, to: layout.size.width, by: 8) {
                    let value =
                        hdr
                        ? Int(luma.load(fromByteOffset: row + 2 * x, as: UInt16.self) >> 6)
                        : Int(luma[row + x])
                    guard abs(value - (hdr ? 64 : 16)) <= 2 else {
                        throw PlaybackError("Final hold at (\(x), \(y)) has luma code \(value)")
                    }
                }
            }
        }
    }
}
