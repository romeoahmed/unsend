import Foundation
import Studio

extension Verify {
    // Compare the subtitle clock to the attacks that move the English type
    // and the singer's mouth. One Chinese word can span several cut samples.
    static func lyrics(_ url: URL) throws {
        let verse = [
            Score.pour[0], Score.freeze[0], Score.forget[0], Score.forget[3],
            Score.colour[0], Score.colour[4], PowerPhrase.first.losing, PowerPhrase.oh,
        ].map { [$0] }

        // The chopped consonant and pronouns pulse in place. Their onsets
        // start new lines, unlike the connected karaoke phrase that follows.
        let syllables = VocalChop.stop + VocalChop.first + VocalChop.you
        let cutups =
            [[VocalChop.get[0]]] + syllables.map { [$0] } + [
                [VocalChop.words[0]], [VocalChop.that[0]], [VocalChop.i[0]],
                [VocalChop.need[0], VocalChop.need[1], VocalChop.need[4]],
            ]
        let hook = [
            [Refrain.forget], [Refrain.lyric[0]], Refrain.turns, Refrain.echoes,
            [Refrain.repeatAt], Refrain.answer, Refrain.replies,
        ]
        let echo = [
            [Refrain.release], [Refrain.lyric[0] + Refrain.echoDelay],
            Refrain.turns.map { $0 + Refrain.echoDelay },
            Refrain.echoes.prefix(4).map { $0 + Refrain.echoDelay },
        ]
        let repeats = [Refrain.terminus, Refrain.eclipse, Refrain.overtide]
        let score = verse + cutups + hook + repeats + echo

        func time(_ field: Substring) throws -> Int {
            guard let parts = field.wholeMatch(of: #/0:([0-5]\d):([0-5]\d)\.(\d\d)/#),
                let m = Int(parts.1), let s = Int(parts.2), let cs = Int(parts.3)
            else { throw CheckFailed(description: "Invalid subtitle time \(field)") }
            return (m * 60 + s) * 100 + cs
        }
        let lines = try String(contentsOf: url, encoding: .utf8).split(whereSeparator: \.isNewline)
        let styles = Set(lines.compactMap { $0.prefixMatch(of: #/Style: ([^,]+),/#)?.1 })
        let rows = lines.filter { $0.hasPrefix("Dialogue:") }
        try expect(rows.count == score.count, "Incomplete subtitle track")
        var previous = 0
        for (row, notes) in zip(rows, score) {
            let fields = row.split(separator: ",", maxSplits: 9, omittingEmptySubsequences: false)
            try expect(fields.count == 10, "Malformed subtitle \(row)")
            var tick = try time(fields[1])
            let end = try time(fields[2])
            try expect(
                previous <= tick && tick < end && end <= Int(Score.length * 100), "Interval at \(tick)")
            previous = end
            let copy = fields[9].replacing(#/\{[^}]*\}/#, with: "")
            try expect(
                styles.contains(fields[3]) && copy.contains { !$0.isWhitespace },
                "Missing style or lyric at \(tick)")
            let lengths = fields[9].matches(of: #/\\k(\d+)/#).compactMap { Int($0.1) }
            try expect(
                lengths.count == (notes.count == 1 ? 0 : notes.count) && lengths.allSatisfy { $0 > 0 },
                "Karaoke lengths at \(tick)")
            for (index, start) in notes.enumerated() {
                // ASS has 10 ms precision. Accept either rounding at a tie.
                try expect(abs(Double(tick) - start * 100) <= 0.500001, "Subtitle onset at \(start)")
                if !lengths.isEmpty { tick += lengths[index] }
            }
            try expect(lengths.isEmpty || tick == end, "Karaoke duration at \(fields[1])")
        }
    }
}
