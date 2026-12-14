import CoreGraphics

// Four banks of switches lead to one terminal. Dynamic programming gives the
// least-time route. The competing runs stay on the paper as ghost lines.
package enum Routes {
    package struct Leg: Sendable {
        package let from, to: Int
        package let cost: Int

        init(_ a: Int, _ b: Int, _ n: Int) {
            from = a
            to = b
            cost = n
        }
    }

    package static let stations: [CGPoint] = [
        pt(148, 551),
        pt(419, 282), pt(419, 551), pt(419, 820),
        pt(721, 282), pt(721, 551), pt(721, 820),
        pt(1023, 282), pt(1023, 551), pt(1023, 820),
        pt(1325, 282), pt(1325, 551), pt(1325, 820),
        pt(1649, 551),
    ]
    package static let legs: [Leg] = [
        Leg(0, 1, 4), Leg(0, 2, 5), Leg(0, 3, 3),
        Leg(1, 4, 4), Leg(1, 5, 1), Leg(2, 5, 4), Leg(3, 6, 5),
        Leg(4, 7, 1), Leg(5, 7, 5), Leg(5, 8, 3), Leg(5, 9, 1), Leg(6, 9, 3),
        Leg(7, 10, 5), Leg(8, 10, 1), Leg(8, 11, 5), Leg(9, 11, 1), Leg(9, 12, 3),
        Leg(10, 13, 2), Leg(11, 13, 3), Leg(12, 13, 5),
    ]

    // Legs are stored in topological order, so one pass suffices.
    package static let fastest: [Int] = {
        var cost = [Int](repeating: Int.max, count: stations.count)
        var route = [[Int]](repeating: [], count: stations.count)
        cost[0] = 0
        for (i, edge) in legs.enumerated() where cost[edge.from] < Int.max {
            let total = cost[edge.from] + edge.cost
            if total < cost[edge.to] {
                cost[edge.to] = total
                route[edge.to] = route[edge.from] + [i]
            }
        }
        return route[stations.count - 1]
    }()
    package static let stops = [0] + fastest.map { legs[$0].to }
}
