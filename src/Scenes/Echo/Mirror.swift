import CoreGraphics

extension Canvas {
    func behindBars(_ t: Double) {
        let b = VocalChop(t, VocalChop.first)
        let f = t - VocalChop.first[0]
        let swirl = sin(f * 4.21)
        let breath = Score.swell(t, phase: VocalChop.first[0])
        let zoom = ease(0.28, 1.89, f)
        let center = pt(872 + 164 * swirl, 533 + 88 * cos(4.1 * f))
        var p = Pose(t)
        p.tilt = -0.09 + 0.23 * zoom
        p.turn = -0.87 + 1.67 * ease(0.3, 1.59, f)
        p.air = 1.24
        p.tension = 0.41 + 0.39 * breath
        p.nod = 0.73 - 1.23 * zoom
        p.glow = 0.41 + 0.41 * b.attack
        p.reflection = 0.87
        p.gaze = -5.9 + 11.7 * ease(0.91, 1.09, f)
        p.sing(0.84)
        p.blink(116.93, 0.03)
        let scale = (2.26 + 1.57 * zoom) * (1 + 0.032 * breath)
        rect(0, 0, 1920, 1080, .red)
        let large = box(-272, 49, 2464, 985)
        title("III", .voice, large, .wine)
        let slot = box(439 + 92 * swirl, -178, 1101, 1444)
        let shutter = snap(0, 0.28, f)
        let angle = 0.17 - 0.24 * zoom
        camera(pt(960, 540), pt(960, 540), 1, angle) {
            let w = slot.width * shutter
            mask(box(slot.midX - w / 2, -325, w, 1944)) {
                rect(-315, -326, 2740, 1855, .navy)
                moon(pt(730 + 711 * zoom, 515), 480, .wine, shadow: .ivory)
                illuminated(0.09, 0.31, 2847 - wrap(f * 2581, 3421)) {
                    camera(pt(0, 323), center, scale, -angle + 0.041 * swirl) { drawPortrait(p) }
                }
                for i in 0...12 {
                    let y = Double(i) * 124 - 183
                    let s = Score.hit(f, Double(i) * 0.125, 8)
                    if s > 0.002 {
                        rect(-198, y, 2427, 24, .coal.alpha(s))
                        rect(-213, y + 31, 2620, 6, .ivory.alpha(s))
                    }
                }
                let h = 191 + 142 * ease(1.03, 1.91, f)
                rect(-461, -412, 2713, 404 + h, .coal)
                rect(-461, 1082 - h, 2713, 692, .coal)
                for side in [-1.0, 1] {
                    let y = 540 + side * (540 - h)
                    rect(-461, y - 4, 2713, 8, .ivory)
                }
            }
            for side in [-1.0, 1.0] {
                let u = slot.midX + side * (w * 0.5 + 193)
                place(u, 540, 0, 0.77 + 0.098 * b.attack) {
                    title("I", .voice, box(-205, -551, 410, 1102), .ivory)
                    contour("I", .voice, box(-205 - 64 * side, -551, 410, 1102), .navy, 6.1)
                    for i in 0...12 {
                        let y = Double(i) * 132 - 819 + wrap(404 * f, 132)
                        rect(side * 297, y, 87, 52, .coal)
                    }
                }
            }
        }
        let passage = snap(1.59, 1.99, f)
        if passage > 0 {
            let r = 1156 - 939 * passage
            context.addRect(box(0, 0, 1920, 1080))
            context.addEllipse(in: box(960 - r, 540 - r, r * 2, r * 2))
            fill(.coal)
            context.fillPath(using: .evenOdd)
            ring(960, 540, r + 12, 28, .ivory)
        }
    }

    func destination(_ t: Double) {
        let b = VocalChop(t, VocalChop.you)
        let f = t - VocalChop.you[0]
        let drift = sin(f * 3.71)
        let z = 0.67 + 0.33 * snap(0, 0.39, f) + 0.05 * b.attack
        let ink = Ink.dusk.to(.blue, 0.71)
        let off = ease(1.41, 2, f)
        let center = pt(960 + 60 * drift, 514 + 14 * cos(f * 5.32) - 336 * off)

        rect(0, 0, 1920, 1080, .coal)
        for j in -1...5 {
            let y = Double(j) * 244
            path(.lake, 9, -11, y) { self.cubicTo(734, y - 103, 1122, y + 222, 1937, y + 58) }
            path(.wine, 16, -11, y + 31) { self.cubicTo(734, y - 72, 1122, y + 253, 1937, y + 89) }
        }
        camera(.zero, center, z * (1 + off * 0.93), -0.069 * drift) {
            let r = box(-778, -337, 1556, 674)
            let p = box(-795, -320, 1556, 674)
            title("YOU", .headline, p, ink)
            title("YOU", .headline, r, .ivory)
            stencil("YOU", .headline, r) {
                let y = 419 - 790 * ease(0.107, 1.63, f)
                rect(-917, y, 1834, 782, .red)
                for j in -4...4 {
                    let d = Double(j) * 194 + wrap(f * 481, 194)
                    line(pt(d - 278, -341), pt(d + 91, 342), 17, .wine.alpha(0.32))
                }
                place(-1076, 0) {
                    train(front: 1172 - 913 * f, top: y - 85, scale: 0.43, cars: 5)
                }
                for j in 0...19 {
                    let x = Double(j) * 91 - 864
                    disc(x, 295, 12, .coal)
                }
            }

            for side in [-1.0, 1] {
                let d = side * (355 + 14 * b.hat)
                line(pt(-800, d), pt(800, d), 5, .ivory)
                line(pt(-800, d + 19 * side), pt(800, d + 19 * side), 5, .red)

                // The missing downbeat leaves the last addressee unprinted.
                for i in -2...2 where side < 0 || i != 0 {
                    let x = Double(i) * 332 + 53 * side * drift
                    let phase = sin(f * 5.7 + Double(i) * 0.8)
                    place(x, d + 81 * side, 0.046 * phase, 1 + 0.071 * b.attack) {
                        title("to", .voice, box(-51, -43, 102, 86), .ivory)
                        if side < 0 || i != -1 { arrow(pt(92, 1), pt(176, 1), 17, .red) }
                    }
                }
            }

            let y = 116 * b.hat
            let x = -610 + 331 * Double(b.index)
            if b.index > 0 {
                ring(x, y, 88 + 224 * (1 - b.attack), 7, .ivory.alpha(0.46))
                ring(x, y, 127 + 242 * (1 - b.attack), 15, .red.alpha(0.61))
            }
        }
        if off > 0 {
            for side in [-1.0, 1.0] {
                let a = side > 0 ? 1920 - 1009 * off : 0
                rect(a, 0, 1010 * off, 1080, .coal)
            }
        }
    }
}
