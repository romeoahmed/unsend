import CoreGraphics

extension Canvas {
    // Turn a pair of lower triangular attention matrices into wings.
    // Along the leading edge i increases from thorax to tip. Cell (i,j)
    // carries the weight from source j to query i, never a future word.
    func atlas(_ t: Double, _ spread: Double, _ flap: Double, _ yaw: Double, _ fold: Double) {
        let f = t - Interlude.wings
        let wave = PrintBeat(t)
        let order = yaw < 0 ? [1, 0] : [0, 1]
        for head in order {
            let left = head == 0
            let side = left ? -1.0 : 1.0
            let tone: Ink = left ? .ivory : .scarlet
            let low: Ink = left ? .sky : .wine
            let angle = flap * 0.86 + side * yaw
            let cosA = cos(angle)
            let sinA = sin(angle)

            func project(_ i: Double, _ j: Double) -> CGPoint {
                let x = 751 * i - 455 * j * spread
                let y = 488 * j - 310 * i * spread
                let z = x * sinA
                let depth = 1 / (1 + z / 2620)

                return pt(side * (17 + x * cosA) * depth, (y + z * 0.37) * depth)
            }
            let roots = [project(0, 0), project(1, 0), project(1, 1), project(0, 0)]
            let c = Ink.navy.to(low, 0.34 + 0.15 * wave.voice)
            if spread > 0 {
                // Hinged hindwing and ribbon. Both follow the upper panel.
                let bottom = project(0.72, 1.019)
                let outer = project(0.97, 1.087)
                let joint = project(0.773, 0.594)
                let wing = project(0.86, 0.96)
                let corner = bottom + pt(side * (149 + 46 * cos(f * 6.61)) * cosA, -11 + 57 * sinA)
                let tip = corner + pt(side * (37 + 34 * cos(f * 6.8 + 1)), 114 + 66 * sinA)
                let hinge = pt(side * 12, 32)
                let a = joint.to(corner, spread)
                let b = joint.to(bottom, spread)
                let v = joint.to(tip, spread)

                polygon([hinge, joint, outer.to(wing, spread), a, b], low)
                polygon([hinge, joint, a], tone)
                polygon([b, a, v], tone)
                polygon([b, b.to(a, 0.44), v], low)
                line(hinge, a, 3, .coal)
                line(b, a, 3, .coal)
                let spot = b.to(joint, 0.41)
                disc(spot, 22 * spread, .coal)
                ring(spot, 14 * spread, 4, tone)
            }
            polygon(roots, c)
            let op = 1 - fold
            for i in 0...8 {
                let age = f - Double(i) * 0.25
                let active = bell(0, 0.079, 0.25, 0.329, age)
                let presence = snap(Double(i) * 0.123, 0.51 + Double(i) * 0.123, f)
                for j in 0...i {
                    let u = Double(i) / 9
                    let v = Double(j) / 9
                    let a = project(u, v)
                    let b = project(u + 1 / 9, v)
                    let d = project(u + 1 / 9, v + 1 / 9)
                    let e = project(u, v + 1 / 9)
                    let value = take.attention[head][i][j]
                    let m = sqrt(value)
                    let hot = sat(0.088 + 0.77 * m + 0.21 * wave.voice + 0.33 * active)
                    let shade = c.to(tone, hot * presence * op + fold)
                    let mid = project(u + 1 / 18, v + 1 / 18)

                    polygon([a, b, d, e], shade)
                    strip([a, b, d, e, a], 2.84, .coal.alpha(0.94 * op))
                    let size = (3.1 + 15 * m) * (1 + 0.3 * active) * snap(0, 0.107, f - 0.109 * Double(i))
                    if size > 0 && op > 0 {
                        disc(mid, size, .coal.alpha(op))
                        disc(mid, size * 0.68, Ink.ivory.to(.scarlet, active).alpha(op))
                    }
                }
            }
            strip(Array(roots.prefix(3)), 7, tone)
            if fold > 0 {
                let a = project(0.004, 0.061)
                let b = project(0.998, 0.006)
                let c = project(0.928, 0.948)
                polygon([a, b, c], low.alpha(fold))
                line(a, b, 5, tone.to(.ivory, 0.81 * fold))
                let pin = project(0.764, 0.224)
                disc(pin, 48 * fold, .coal)
                disc(pin.x - 6, pin.y - 3, 31 * fold, .ivory)
            }
        }
        shape(.coal, 0, -129) {
            quadTo(-59, -76, -23, 64)
            lineTo(0, 268)
            lineTo(23, 64)
            quadTo(59, -76, 0, -129)
        }
        for side in [-1.0, 1.0] {
            let a = side * (141 + 18 * cos(f * 6.03))
            path(.ivory, 5, side * 11, -84) { quadTo(a * 0.16, -225, a, -288) }
            star(pt(a, -288), 21, .red, 0.5 * t)
        }
        line(pt(0, -87), pt(0, 125), 8, .scarlet)
        disc(0, -118, 36, .coal)
        ring(0, -118, 24, 4, .ivory)
        star(pt(0, -118), 16 + 8 * wave.voice, .scarlet)
    }

    func attentionWings(_ t: Double) {
        let f = t - Interlude.wings
        let b = PrintBeat(t)
        let spread = ease(0.61, 2.43, f)
        let fold = ease(2.81, 4.13, f)
        let air = ease(1.42, 2.82, f)
        let flap = (0.68 + 0.74 * sin(f * 10.3 + 1.16 * ease(2.5, 4, f))) * air
        let yaw = 0.25 * cos(f * 3.61)
        let lift = sin(f * 2.879)
        let move = pt(960 + 89 * sin(f * 1.57), 354 + 143 * spread + lift * 37 - 147 * fold)
        let size = 1.02 + 0.03 * (1 - spread) - 0.47 * fold + 0.043 * b.kick

        gradient(.navy, .dusk, pt(234, 244), pt(1627, 896))
        firmament(f, pt(1001, 553), 0.35 * f, 0.045, 0.81)
        let y = 1412 - 910 * ease(0.67, 2.92, f)
        moon(pt(943 + 165 * sin(f * 1.47), y), 357 + 129 * spread + 18 * b.kick, .red, shadow: .wine)
        blocks(-249 * f, 1581 - 273 * fold, 1.17, .coal, .sky, seed: 7351)
        let drop = 171 + 67 * lift + 217 * spread
        for i in 0..<4 {
            let a = Double(i)
            path(.coal, 4, -7, -31 + 18 * a) { quadTo(748, drop + 81 * a, 1945, -51 - 27 * a) }
        }
        if fold > 0 {
            place(1382, 1442 - 450 * fold, 0.241 + 0.047 * fold, 8.64) {
                openPalm(Palm(0.23 + 0.38 * fold), sleeve: true)
            }
        }
        place(move, -0.081 + 0.233 * lift, size) {
            atlas(t, spread, flap, yaw, fold)
        }
        let clear = bell(0.048, 0.31, 1.205, 1.49, f)
        if clear > 0 {
            let y = 912 + 336 * (1 - clear)
            place(925 + 124 * lift, y, 0.027, 0.85) {
                rect(-301, -105, 602, 210, .coal.alpha(0.75))
                rect(-301, -105, 10, 210, .scarlet)
                impression(.attention, box(-271, -85, 542, 170), .ivory)
            }
        }
    }
}
