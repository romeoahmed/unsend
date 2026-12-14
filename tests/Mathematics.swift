import Darwin
import Studio

extension Verify {
    static func models() throws {
        let basis = (0..<DecoderTake.width).map { i in
            DecoderTake.project((0..<DecoderTake.width).map { $0 == i ? 1 : 0 })
        }
        for i in 0..<3 {
            for j in 0..<3 {
                let entry = basis.reduce(0.0) { $0 + $1[i] * $1[j] }
                try expect(abs(entry - (i == j ? 1 : 0)) < 1e-9, "Projection basis must be orthonormal")
            }
        }
        try gradients()
        try itinerary()
    }

    static func gradients() throws {
        let network = Network.example
        let inputs = network.activations[0]

        func loss(_ input: [Double], _ weights: [[[Double]]]) -> Double {
            let output = weights.reduce(input) { activations, matrix in
                matrix.map { row in
                    tanh(zip(row, activations).map(*).reduce(0, +))
                }
            }
            let error = output[0] - network.target
            return 0.5 * error * error
        }

        // Compare every printed edge and each input against central differences.
        let h = 1e-5
        for i in inputs.indices {
            var a = inputs
            var b = inputs
            a[i] += h
            b[i] -= h
            let delta = loss(a, network.weights) - loss(b, network.weights)
            try expect(abs(delta / (2 * h) - network.gradients[0][i]) < 1e-8, "Input derivative")
        }
        for (layer, matrix) in network.weights.enumerated() {
            for (j, row) in matrix.enumerated() {
                for i in row.indices {
                    var a = network.weights
                    var b = network.weights
                    a[layer][j][i] += h
                    b[layer][j][i] -= h
                    let numeric = (loss(inputs, a) - loss(inputs, b)) / (2 * h)
                    let exact = network.gradients[layer + 1][j] * network.activations[layer][i]
                    try expect(abs(numeric - exact) < 1e-8, "Incorrect gradient at \(layer), \(j), \(i)")
                }
            }
        }
    }

    static func itinerary() throws {
        try expect(
            Perceptron.changes.count == Perceptron.accents.count + 1,
            "The boundary must reach its mark in six moves")
        for (blade, i) in Perceptron.changes {
            let misses = Perceptron.stations.indices.filter {
                let p = Perceptron.stations[$0]
                return blade.classify(p.at) != p.destination
            }
            try expect(i.map(misses.contains) ?? misses.isEmpty, "Moved the line for a correct point")
        }
        try expect(Perceptron.changes.last?.selected == nil, "The signals are still misclassified")
        try expect(
            Routes.stops.count == 6 && Routes.stops.last == Routes.stations.count - 1,
            "The six signs need a complete route")
        let cost = Routes.fastest.reduce(0) { $0 + Routes.legs[$1].cost }

        // This tiny graph is small enough for an independent exhaustive search.
        func shortest(_ node: Int) -> Int? {
            if node == Routes.stations.count - 1 { return 0 }
            return Routes.legs.filter { $0.from == node }.compactMap { edge in
                shortest(edge.to).map { $0 + edge.cost }
            }.min()
        }
        try expect(
            Routes.legs.allSatisfy { $0.to > $0.from } && shortest(0) == cost, "Express route is not minimal")
    }
}
