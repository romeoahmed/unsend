import Darwin

// Both directions of the signal use the same network. The forward pass
// stores activations. The return wave carries dL/dz at each tanh node and
// dL/dx at the input, where there is no activation function.
package struct Network: Sendable {
    package static let example = Network()
    package let activations: [[Double]]
    package let gradients: [[Double]]
    package let weights: [[[Double]]]
    package let target = 0.86

    private init() {
        let sizes = [4, 6, 5, 3, 1]
        var connections = [[[Double]]]()
        var forward = [[0.57, -0.31, 0.43, 0.91]]
        for layer in 1..<sizes.count {
            let input = forward[layer - 1]
            let matrix = (0..<sizes[layer]).map { row in
                input.indices.map { column in
                    1.8 * randomUnit(layer * 1334 + row * 31 + column) - 0.9
                }
            }
            connections.append(matrix)
            let output = matrix.map { row in
                let sum = zip(row, input).reduce(0.0) { $0 + $1.0 * $1.1 }
                return tanh(sum)
            }
            forward.append(output)
        }

        // Start with half the squared error, then multiply by the transpose
        // of each weight matrix and the local derivative of tanh.
        var backward = sizes.map { [Double](repeating: 0, count: $0) }
        let last = forward.count - 1
        let output = forward[last][0]
        backward[last][0] = (output - target) * (1 - output * output)
        for layer in connections.indices.reversed() {
            let downstream = backward[layer + 1]
            for i in forward[layer].indices {
                var sum = 0.0
                for j in downstream.indices {
                    sum += connections[layer][j][i] * downstream[j]
                }
                let value = forward[layer][i]
                backward[layer][i] = layer == 0 ? sum : (1 - value * value) * sum
            }
        }

        activations = forward
        weights = connections
        gradients = backward
    }
}

// Exact iterates of gradient descent with a step of 0.18 on (x² + 9y²) / 2.
// The steep axis alternates sign, making the letter cross the valley floor.
enum Descent {
    static func sample(_ i: Int) -> SIMD3<Double> {
        let k = Double(i)
        let x = 1.85 * pow(0.82, k)
        let y = 0.96 * pow(-0.62, k)
        return mark(x, y)
    }

    static func mark(_ x: Double, _ y: Double) -> SIMD3<Double> {
        SIMD3<Double>(x, y, (x * x + 9 * y * y) / 2)
    }
}
