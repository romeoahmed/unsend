import CoreGraphics

extension Canvas {
    private static let tailSection = (0...6).map { j in
        let angle = Double(j) * .pi / 6
        return pt(cos(angle), 0.18 * sin(angle))
    }

    func profileTail(_ p: Pose) {
        let h = p.time * 2.24
        let v = cos(h) * p.air
        let w = sin(h - 0.91) * p.air
        let pull = p.drift
        let a = pt(281, 638)
        let b = pt(474 + 34 * v + 178 * pull, 751 - 60 * pull)
        let air = ease(0.08, 0.61, pull)
        let d = pt(510 + 15 * v + 618 * pull, 1060 - 153 * pull - 37 * w * air)

        // Rotate the tangent out of the curl as she accelerates. Blending
        // the two handles directly would turn them through a cusp.
        let bend = mix(2.31 + 0.08 * v, 0.28 + 0.31 * w, air)
        let tangent = dir(bend)
        let c = d - tangent * (201 + 54 * pull)
        let e = d + tangent * (121 + 48 * pull)
        let f = pt(306 + 87 * v, 1213 + 74 * w).to(d + pt(244 + 72 * pull, 42 + 108 * w), air)
        let g = pt(268 + 71 * v, 1042 + 81 * w).to(d + pt(345 + 255 * pull, -47 + 156 * w), air)

        func spine(_ t: Double) -> CGPoint {
            t < 0.64 ? cubic(a, b, c, d, t / 0.64) : cubic(d, e, f, g, (t - 0.64) / 0.36)
        }
        scaledTail(38, spine)
    }

    // Resample the spine by distance along the curve. The scale rows get
    // shorter towards the tip and stay evenly spaced across Bézier joins.
    func scaledTail(_ n: Int, taper: Double = 0, _ spine: (Double) -> CGPoint) {
        let steps = n * 4
        let trace = (0...steps).map { spine(Double($0) / Double(steps)) }
        var run = [0.0]
        run.reserveCapacity(steps + 1)
        for i in 1...steps {
            let d = trace[i] - trace[i - 1]
            run.append(run[i - 1] + hypot(d.x, d.y))
        }
        var segment = 1
        let centers = (0...n).map { i in
            let u = Double(i) / Double(n)
            let length = (u + 0.616 * u * (1 - u)) * run[steps]
            while segment < steps && run[segment] < length { segment += 1 }
            let f = (length - run[segment - 1]) / max(0.001, run[segment] - run[segment - 1])
            return trace[segment - 1].to(trace[segment], f)
        }

        // Each section has six facets. Keep the seven shared vertices inline
        // so the scales and the two contours meet at the same points.
        typealias Section = InlineArray<7, CGPoint>
        let rows = centers.indices.map { i in
            let k = Double(i) / Double(n)
            let shoulder = 1 + 0.099 * sin(k * 4.65)
            let r = (55 * pow(1 - k, 1.068) * shoulder + 1.17) * (1 - taper * ease(0.67, 1, k))
            let tangent = centers[min(i + 1, n)] - centers[max(0, i - 1)]
            let normal = pt(tangent.y, -tangent.x) * (r / max(0.01, hypot(tangent.x, tangent.y)))
            let along = pt(-normal.y, normal.x)

            return Section { j in
                let section = Self.tailSection[j]
                return centers[i] + normal * section.x + along * section.y
            }
        }

        let edge = rows.map { $0[0] } + rows.reversed().map { $0[6] }
        polygon(edge, .silk)
        let tones: [Ink] = [.shadow, .periwinkle, .silk, .ice, .pearl, .periwinkle]
        for (j, ink) in tones.enumerated() {
            let ridge = rows.map { $0[j] } + rows.reversed().map { $0[j + 1] }
            polygon(ridge, ink)
        }
        cut(edge) {
            for i in 0..<n - 2 {
                let k = Double(i) / Double(n)
                let alpha = 1 - ease(0.63, 0.94, k)
                for j in 1...5 where (i + j).isMultiple(of: 2) {
                    let a = rows[i][j]
                    let b = rows[i + 1][j + 1]
                    let c = rows[i + 2][j]
                    let d = rows[i + 1][j - 1]
                    let apex = a.to(c, 0.43)

                    polygon([a, b, apex, d], .dusky.alpha(0.098 * alpha))
                    polygon([d, apex, c], .ice.alpha(0.32 * alpha))
                    strip([d, c, b], 1.57 - 0.74 * k, .shadow.alpha(alpha))
                    strip([d.to(a, 0.1), c.to(a, 0.09), b.to(a, 0.1)], 1.21, .ice.alpha(0.76 * alpha))
                }
            }
        }
        strip(edge, 1.63, .plum, closed: true)
        for i in stride(from: n - 14, through: 2, by: -2) {
            let a = rows[i][0]
            let b = rows[i + 2][0]
            let v = b - a
            let height = 0.39 * (1 - Double(i) / Double(n))
            let ridge = pt(v.y, -v.x) * height
            let crest = b + v * 0.19 + ridge * 0.81

            inked(.silk, .lead, 1.17, a) {
                quadTo(a + v * 0.51 + ridge, crest)
                quadTo(b + ridge * 0.2, b)
            }
            polygon([a, crest, b], .periwinkle)
        }
    }
}
