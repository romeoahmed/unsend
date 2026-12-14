import CoreGraphics

// The red and pearl lamps represent two classes in the plane. The switch
// moves only when the perceptron misclassifies the selected lamp.
package enum Perceptron {
    package struct Stop: Sendable {
        package let at: CGPoint
        package let destination: Int

        init(_ x: Double, _ y: Double, _ label: Int) {
            at = pt(x, y)
            destination = label
        }
    }

    package static let stations: [Stop] = [
        Stop(-0.8, 0.68, 0), Stop(-0.54, -0.24, 0), Stop(-0.61, 0.33, 0),
        Stop(-0.28, 0.12, 0), Stop(-0.31, 0.75, 0), Stop(0.09, 0.62, 0),
        Stop(0.33, -0.76, 1), Stop(0.74, -0.42, 1), Stop(0.37, -0.15, 1),
        Stop(0.78, 0.14, 1), Stop(0.58, 0.59, 1), Stop(-0.05, -0.65, 1),
    ]

    package struct Boundary: Sendable {
        var weights: CGPoint
        var bias: Double

        func score(_ p: CGPoint) -> Double { weights.x * p.x + weights.y * p.y + bias }
        package func classify(_ p: CGPoint) -> Int { score(p) >= 0 ? 1 : 0 }

        func to(_ other: Boundary, _ f: Double) -> Boundary {
            Boundary(weights: weights.to(other.weights, f), bias: mix(bias, other.bias, f))
        }
    }

    // One correction per accent. Keep the final state so the drawing and the
    // convergence check see the same result after the last move.
    package static let accents = [0.126, 0.375, 0.616, 0.875, 1.115, 1.371]

    package typealias Step = (boundary: Boundary, selected: Int?)
    package static let changes: [Step] = {
        var line = Boundary(weights: pt(-0.45, -0.72), bias: 0.15)
        var history: [Step] = []

        for _ in 0...accents.count {
            let errors = stations.indices.filter {
                line.classify(stations[$0].at) != stations[$0].destination
            }
            let selected = errors.max { abs(line.score(stations[$0].at)) < abs(line.score(stations[$1].at)) }
            history.append((line, selected))
            guard let selected else { break }
            let stop = stations[selected]
            let delta = 0.55 * Double(stop.destination - line.classify(stop.at))
            line.weights = line.weights + stop.at * delta
            line.bias += delta
        }

        return history
    }()
}
