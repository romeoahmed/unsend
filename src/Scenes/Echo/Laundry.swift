import CoreGraphics

extension Canvas {
    // Letter cards on a clothesline. Tangent vectors on an orbital path
    // determine the orientation of each board until the string is pulled flat.
    private func typeLine(_ copy: String, _ f: Double, _ b: VocalChop, _ red: Bool) {
        let scene = Array(copy)
        let s = Double(scene.count - 1) * 0.5
        let step = red ? 365.0 : 317.0
        let angle = 0.41 + 1.4 * f
        let wind = sin(3.67 * f)
        let cam = Orbit(
            center: pt(960, 517 + 51 * wind), yaw: angle, pitch: 0.34 + wind * 0.27, radius: 584,
            distance: 4.81)
        let pulled = snap(red ? 0.02 : 0.29, red ? 0.68 : 1.02, f)

        func orbital(_ i: Double) -> SIMD3<Double> {
            let a = (i - s) * 0.87 - angle * 0.26
            return SIMD3<Double>(1.29 * sin(a), 1.29 * cos(a), 0.54 * sin(a - 1.7 * f))
        }

        func knot(_ v: Double) -> CGPoint {
            let p = cam.project(orbital(v))
            let dst = pt(960 + (v - s) * step, 518 - 119 * cos(0.79 * (v - s) + 4.45 + f * 2.09))
            return p.to(dst, pulled)
        }
        let points = (-28...110).map { knot(Double($0) * 0.064) }
        for (i, point) in points.enumerated() {
            let p = point - pt(0, 267)
            if i == 0 { context.move(to: p) } else { context.addLine(to: p) }
        }
        pen(.coal, 10)
        context.strokePath()
        let order = scene.indices.sorted { cam.view(orbital(Double($0))).z < cam.view(orbital(Double($1))).z }
        for i in order {
            let k = Double(i)
            let target = knot(k)
            let u = knot(k + 0.002) - knot(k - 0.002)
            let sail = 1 - pulled
            let a = cos(3.31 * f + 1.31 * k)
            let down = ease(1.37 + 0.071 * k, 1.91 + 0.054 * k, f)
            let y = target.y + 43 * sin(5.26 * f + 0.81 * k) + down * 1172
            let c: Ink = red ? (i == b.index ? .ivory : .red) : ((i + b.index) % 5 == 1 ? .red : .ivory)
            let theta = atan2(u.y, u.x)
            let z = cam.view(orbital(k)).z
            let aspect = 1 + 0.19 * sail * z + 0.044 * b.attack
            let rotateY = cos(sail * (2.3 * k - 3.1 * f) + 0.13 * a)
            let lean = 0.083 * a + 0.67 * down + 0.53 * theta * sail
            let drop = doubleSway(f, k)
            let hook = pt(target.x, y) + dir(lean - .pi / 2) * ((224 + 18 * drop) * aspect)

            line(target - pt(0, 267), hook, 5, .coal)
            if abs(rotateY) < 0.02 { continue }
            place(target.x, y, lean, aspect) {
                context.concatenate(CGAffineTransform(a: rotateY, b: 0.025 * drop, c: 0, d: 1, tx: 0, ty: 0))
                let rect = box(-143, -213, 286, 426)
                rounded(rect.offsetBy(dx: 15, dy: 17), 15, .coal.alpha(0.69))
                rounded(rect, 11, c)
                frameLine(rect.insetBy(dx: 13, dy: 14), 3, .coal)
                for side in [-1.0, 1.0] {
                    for k in -4...4 { disc(side * 142, Double(k) * 39, 5.8, .coal) }
                }
                disc(0, -175, 13, .coal)
                ring(0, -175, 19, 3, .navy)
                let hook = pt(0, -224 - 18 * drop)
                line(hook, pt(0, -174), 15, .coal)
                line(hook, pt(0, -174), 5, .sky)
                if rotateY > 0 {
                    let glyph = String(scene[i])
                    let w: Double = ["T": 196.0, "W": 233, "H": 188, "A": 218][glyph] ?? 186
                    title(glyph, .headline, box(-w / 2, -123, w, 259), .coal)
                    for j in 0..<12 {
                        let x = Double(j) * 14.91 - 85
                        self.rect(x, 157, 6 + 3.7 * randomUnit(j * 73 + i), 21, .coal)
                    }
                } else {
                    self.rosette(0, 0, 97, 0.1 * f)
                }
            }
        }
        if !red {
            let w = 1 - ease(0.423, 0.711, f)
            if w > 0 {
                place(768 + 161 * f, 531 + 971 * (1 - w), 0.071 - 0.28 * f, 0.79 + w * 0.37) {
                    rect(-397, -188, 794, 376, .coal)
                    word("the", .voice, box(-269, -145, 538, 290), .ivory, f, 0.115)
                }
            }
        }
    }

    private func doubleSway(_ t: Double, _ index: Double) -> Double {
        sin(4.21 * t + 0.28 * index) + 0.367 * cos(6.13 * t - index)
    }

    func laundry(_ t: Double, next: Bool) {
        let events = next ? VocalChop.that : VocalChop.words
        let f = t - events[0]
        let b = VocalChop(t, events)
        let x = t - VocalChop.words[0]
        let sky = Ink.dusk.to(.wine, ease(1.11, 3.71, x))
        let wash = ease(1.86, 2.34, x)

        gradient(.coal, sky, pt(286, -77), pt(420, 936))
        let sun = pt(1281 - 190 * x, 442 + 84 * sin(x * 2.82))
        moon(sun, 391 + 25 * b.attack, .red, shadow: .coal)
        firmament(t, sun, 0.01 * t, 0.031, 0.57)
        blocks(-358 * x, 1129, 0.86, .navy, .sky, seed: 361)
        blocks(-698 * x, 1553, 1.63, .coal, .iris, seed: 572)
        let slant = 0.105 * cos(x * 2.04)
        camera(pt(960, 515), pt(960, 546), 1.02 - 0.087 * wash, slant) {
            for side in [-1.0, 1] {
                let mx = 960 + side * (1018 - 64 * sin(x * 3.5))
                mast(mx, 176, 1219, .coal)
            }
            typeLine(next ? "THAT" : "WORDS", f, b, next)
        }
        if next {
            let u = snap(0, 0.88, f)
            let y = 1240 - 376 * u + 438 * ease(1.26, 2, f)
            place(1257 - 223 * f, y, 0.032) {
                rect(-342, -67, 684, 134, .frost)
                rect(-342, -67, 11, 134, .red)
                impression(.conditional, box(-302, -56, 612, 112), .coal)
            }
        }
        paperStream(x, every: 2, origin: pt(-115, 401 + 149 * cos(4 * x)), count: 24, scale: 0.79)
        streaks(x, 80, -1712, .ivory.alpha(0.27), drop: 0.44)
    }
}
