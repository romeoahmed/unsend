import CoreGraphics

extension Canvas {
    static let mothHandoff = pt(477, 402)

    // The two paper wings hinge about the thorax. A yawed camera sees the
    // underside of the near wing on the upstroke. Veins, eyespots and the
    // perforation are printed on that same plane.
    func moth(_ flap: Double, _ yaw: Double = 0, _ paper: Ink = .red, _ pitch: Double = 0.23, rim: Double = 0)
    {
        let dark = paper.to(.coal, 0.38)
        let light = paper.to(.ivory, 0.23)
        let order = yaw >= 0 ? [-1.0, 1.0] : [1.0, -1.0]

        func wing(_ side: Double) {
            let a = flap + side * yaw
            let c = cos(a)
            let s = sin(a)
            guard abs(c) > 0.0002 else { return }
            scope {
                let m = CGAffineTransform(a: c * side, b: -s * sin(pitch), c: 0, d: cos(pitch), tx: 0, ty: 0)
                context.concatenate(m)
                let q = dir(0.66) * 44
                let p = pt(9, -29)
                let k = pt(184, -106)
                let v = pt(151, -14)
                let j = pt(102, 7)
                let base = c > 0 ? paper : dark

                polygon([p, v, pt(96, 73), pt(40, 65), pt(6, 9)], base)
                polygon([pt(6, 7), pt(102, 7), pt(40, 65)], dark)
                polygon([pt(40, 65), pt(102, 7), pt(74, 54), pt(83, 151)], base)
                polygon([pt(40, 65), pt(71, 43), pt(83, 151)], light)
                polygon([p, pt(92, -88), k, v, j, q, pt(6, 7)], base)
                polygon([p, k, pt(92, -88)], light)
                polygon([q, k, v, j], dark)
                polygon([p, pt(69, -31), pt(6, 7)], light)
                line(p, k, 2, .ivory.alpha(0.74))
                line(pt(20, -1), pt(156, -58), 1.6, .ivory.alpha(0.7))
                line(pt(9, 7), q, 1.8, .ivory)
                if rim > 0 {
                    let edge = Ink.ice.alpha(0.82 * rim)
                    strip([p, pt(92, -88), k, v, pt(96, 73)], 3.4, edge)
                    strip([pt(74, 54), pt(83, 151), pt(40, 65)], 2.8, edge)
                }
                disc(125, -51, 14, .coal)
                disc(123, -55, 8.7, .ivory)
                disc(59, 37, 7, .ivory)
                for j in 0..<4 {
                    let x = Double(j)
                    disc(101 + 13 * x, -6 - 5 * x, 2.7, .ivory)
                }
            }
        }

        // A folded wing crosses the centre line and covers the thorax.
        for side in order where cos(flap + side * yaw) > 0 { wing(side) }
        scope {
            context.scaleBy(x: 1, y: cos(pitch))
            shape(.coal, 0, -51) {
                quadTo(19, -32, 7, 14)
                lineTo(0, 68)
                lineTo(-7, 14)
                quadTo(-18, -33, 0, -51)
            }
            line(pt(0, -27), pt(0, 20), 3.7, light)
            disc(0, -45, 11, .coal)
            for side in [-1.0, 1.0] {
                path(.coal, 4, side * 3, -41) { quadTo(side * 5, -81, side * 42, -97) }
                line(pt(side * 13, -72), pt(side * 39, -102), 6, paper)
            }
        }

        for side in order where cos(flap + side * yaw) < 0 { wing(side) }
    }
}
