import Foundation

// A recorded run of the small causal language model in tools/train.py.
// The printer, the observatory and the platform all read this same take.
package struct DecoderTake: Sendable {
    package static let width = 16

    struct Token: Sendable {
        let word: String
        let embedding, position: [Double]
        let point, offset: SIMD3<Double>
    }

    struct Prediction: Sendable {
        let word: String
        let probability: Double
        let percentage: String
    }

    let tokens: [Token]
    let attention: [[[Double]]]
    let predictions: [Prediction]

    enum Fault: Error { case mismatchedPrompt, malformedVector, invalidDistribution, futureKey }

    // The training script records matrices. Bind each row to its token once
    // so the printer and orrery can never mix up the two projections.
    init(_ file: URL) throws {
        struct Recording: Decodable {
            let words, options: [String]
            let embeddings, positions: [[Double]]
            let attention: [[[Double]]]
            let probability: [Double]
        }

        let record = try JSONDecoder().decode(Recording.self, from: Data(contentsOf: file))
        guard record.words.joined(separator: " ") == "forget the words that I need you to hear",
            record.options == ["you", "time", "help"]
        else { throw Fault.mismatchedPrompt }

        let count = record.words.count
        for matrix in [record.embeddings, record.positions] {
            guard matrix.count == count, matrix.allSatisfy({ $0.count == Self.width })
            else { throw Fault.malformedVector }
        }
        tokens = record.words.indices.map { i in
            let embedding = record.embeddings[i]
            let position = record.positions[i]
            return Token(
                word: record.words[i], embedding: embedding, position: position,
                point: Self.project(embedding), offset: Self.project(position))
        }

        attention = record.attention
        guard attention.count == 2 else { throw Fault.malformedVector }
        for head in attention {
            guard head.count == count else { throw Fault.malformedVector }
            for (i, row) in head.enumerated() {
                guard row.count == count, row.allSatisfy({ (0...1).contains($0) }),
                    abs(row.reduce(0, +) - 1) < 1e-5
                else { throw Fault.invalidDistribution }
                guard row.dropFirst(i + 1).allSatisfy({ $0 == 0 }) else { throw Fault.futureKey }
            }
        }

        // The sails show only the three most likely words. The remaining
        // vocabulary has a small nonzero mass, so keep the original values.
        let probabilities = record.probability
        guard probabilities.count == record.options.count,
            probabilities.allSatisfy({ (0...1).contains($0) }),
            probabilities == probabilities.sorted(by: >),
            (0.99...1.00001).contains(probabilities.reduce(0, +))
        else { throw Fault.invalidDistribution }
        let style = FloatingPointFormatStyle<Double>.Percent()
            .precision(.fractionLength(1)).locale(Locale(identifier: "en_US"))
        predictions = zip(record.options, probabilities).map { word, probability in
            Prediction(
                word: word.uppercased(), probability: probability, percentage: probability.formatted(style))
        }
    }

    // Project both embeddings and position offsets into the same three
    // coordinates. The Fourier basis is fixed throughout the shot.
    private static let basis = (0..<width).map { index in
        let angle = tau * Double(index) / Double(width)
        return SIMD3(cos(3 * angle), sin(3 * angle), cos(4 * angle)) / sqrt(Double(width) / 2)
    }

    package static func project(_ vector: [Double]) -> SIMD3<Double> {
        var point = SIMD3<Double>.zero
        for (axis, component) in zip(basis, vector) { point += axis * component }
        return point
    }
}
