import Foundation
import Studio

struct RenderError: Error, CustomStringConvertible {
    let description: String

    init(_ message: String) { description = message }
}

struct RenderRequest: Sendable {
    let model, equations, shader: URL
    let song, meterURL: URL?
    let format: FrameFormat
    let subject: Subject
    let frames: Range<Int>
    let workers: Int

    init(_ arguments: ArraySlice<String>) throws {
        var input = arguments
        guard let mode = input.popFirst(), let subject = Subject(rawValue: mode) else {
            throw RenderError("Expected render sdr|hdr|study|motion followed by options.")
        }
        var options = [String: String]()
        while let key = input.popFirst() {
            guard let value = input.popFirst(), options.updateValue(value, forKey: key) == nil else {
                throw RenderError("Missing or repeated render option \(key).")
            }
        }

        func number(_ name: String, _ range: ClosedRange<Int>, default fallback: Int? = nil) throws -> Int {
            if options[name] == nil, let fallback { return fallback }
            guard let value = options.removeValue(forKey: name).flatMap(Int.init), range.contains(value)
            else { throw RenderError("Expected \(name) in \(range).") }
            return value
        }

        func file(_ name: String) throws -> URL {
            guard let path = options.removeValue(forKey: name) else { throw RenderError("Missing \(name).") }
            return URL(filePath: path)
        }

        let width = try number("--width", 160...3840)
        let first = try number("--first", 0...(Edit.frameCount - 1), default: 0)
        let count = try number("--count", 1...(Edit.frameCount - first), default: 1)
        let workers = try number("--workers", 1...12, default: 1)
        self.workers = min(count, workers)
        self.subject = subject
        frames = first..<(first + count)
        guard width.isMultiple(of: 16),
            subject != .study || frames == 0..<1,
            subject != .motion || Edit.motion.clamped(to: frames) == frames
        else { throw RenderError("Width must be a multiple of 16 and the range must fit the selected reel.") }
        model = try file("--model")
        equations = try file("--equations")
        shader = try file("--shader")
        song = options.removeValue(forKey: "--music").map { URL(filePath: $0) }
        meterURL = options.removeValue(forKey: "--meter").map { URL(filePath: $0) }
        if let key = options.keys.first { throw RenderError("Unknown render option \(key).") }
        format = FrameFormat(width: width, hdr: subject == .hdr, metered: meterURL != nil)
    }
}

func report(_ text: String) {
    FileHandle.standardError.write(Data((text + "\n").utf8))
}

@main struct RenderCommand {
    static func main() {
        signal(SIGPIPE, SIG_IGN)
        do {
            var arguments = CommandLine.arguments.dropFirst()
            switch arguments.popFirst() {
            case "timing": print(Edit.timing)
            case "chapters": print(Edit.chapters, terminator: "")
            case "render":
                let request = try RenderRequest(arguments)
                try Renderer(request).render()
            default: throw RenderError("Expected timing, chapters or render.")
            }
        } catch {
            report("Unsent could not finish. \(error)")
            exit(EXIT_FAILURE)
        }
    }
}
