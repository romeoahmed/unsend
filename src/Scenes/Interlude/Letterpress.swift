import CoreGraphics

extension Canvas {
    // Teeth and holes share an arc length. The paper advances with a short
    // indexing movement followed by a dwell, like a Geneva drive.
    private func drum(_ r: Double, _ teeth: Int, _ angle: Double, _ colour: Ink) {
        let delta = tau / Double(teeth)
        disc(0, 0, r, .coal)
        ring(0, 0, r * 0.84, 0.21 * r, colour)
        ring(0, 0, r * 0.751, 2, .lilac)
        disc(0, 0, r * 0.7, .navy)
        place(0, 0, angle) {
            for i in 0..<teeth {
                place(0, 0, Double(i) * delta) {
                    rect(-r * delta * 0.22, r * 0.91, 0.44 * delta * r, r * 0.148, .coal)
                    rect(-r * delta * 0.16, r * 0.87, 0.32 * delta * r, r * 0.151, colour)
                    rect(-r * delta * 0.083, r * 0.9, 0.166 * delta * r, r * 0.11, .ivory.alpha(0.32))
                }
            }
            for i in 0..<6 {
                place(0, 0, Double(i) * tau / 6) {
                    rect(-0.075 * r, 0, 0.15 * r, 0.721 * r, colour)
                    rect(-0.075 * r, 0.34 * r, 0.031 * r, 0.31 * r, .ivory.alpha(0.61))
                    disc(0.234 * r, 0.406 * r, r * 0.124, .coal)
                    bolt(pt(0, 0.812 * r), r * 0.059, .frost, 0.52)
                }
            }
            disc(0, 0, r * 0.31, colour)
            ring(0, 0, r * 0.25, r * 0.046, .coal)
            bolt(.zero, 0.135 * r, .pearl)
        }
    }

    private func stem(_ n: Int, _ value: Double) -> CGPoint {
        pt((Double(n) - 7.5) * 39, 127 - value * 34)
    }

    private func stamp(_ i: Int, _ token: String, _ vector: [Double], _ hot: Double) {
        let w = [510.0, 299, 523, 391, 61, 392, 302, 196, 395][i]
        let ink = Ink.coal.to(.red, hot)
        rect(-315, -231, 630, 244, ink)
        title(token.uppercased(), .headline, box(-w / 2, -197, w, 176), .ivory, 0.009)
        let mid = 127.0
        line(pt(-323, mid), pt(323, mid), 3, ink)
        for (n, value) in vector.enumerated() {
            let dot = stem(n, value)
            let x = dot.x
            let y = dot.y
            let c: Ink = value < 0 ? .coal : .red

            line(pt(x, mid), pt(x, y), 7, c)
            disc(x, y, 11.6, c)
            disc(x, y, 5.8, .ivory)
        }
        frameLine(box(-315, 31, 630, 196), 3, ink)
    }

    func press(_ t: Double) {
        let f = t - Interlude.press
        let b = PrintBeat(t)
        if f >= 4.24 {
            orrery(t)
            return
        }
        let peel = snap(0, 0.88, f)
        let focus = ease(3.15, 3.96, f)
        let pitch = 730.0

        // Word 2 (WORDS) was already visible behind the blind.
        let progress = min(6.0, floor(f * 2) + ease(0.51, 1, frac(f * 2)))
        let aperture = stem(6, take.tokens[8].embedding[6])
        let stage = pt(0, -109 + 116 * peel).to(aperture, focus)
        let base = (0.921 + 0.044 * b.voice) * pow(3.17, 1 - peel)
        let zoom = base * pow(19.4, focus) + 186 * ease(3.982, 4.24, f)
        let roll = -0.112 - 0.029 * sin(3.74 * f) + 0.36 * focus

        rect(0, 0, 1920, 1080, .coal)
        camera(stage, pt(960, 540), zoom, roll) {
            rect(-1870, -859, 3740, 1718, .navy)
            for i in -10...10 {
                let x = Double(i) * 201
                rect(x - 60, -974, 17, 1851, .dusk)
                rect(x - 31, -974, 2, 1851, .dusk)
            }
            rect(-1837, -344, 3674, 688, .coal)
            rect(-1837, -308, 3674, 616, .ivory.to(.sky, 0.33 * ease(3.08, 3.95, f)))
            for side in [-1.0, 1.0] {
                let y = side * 257
                rect(-1837, y - 2, 3674, 4, .red)
                rect(-1837, side * 313 - 8, 3674, 16, .red)
                rect(-1837, side * 341 - 4, 3674, 8, .sky)
            }
            for j in -1...10 {
                let x = (Double(j - 2) - progress) * pitch
                if abs(x) > 1851 { continue }
                place(x, 0) {
                    for k in 0..<16 {
                        let u = Double(k) * pitch / 16
                        for side in [-1.0, 1.0] {
                            rounded(box(u - 376, side * 282 - 12, 23, 24), 3, .navy)
                        }
                    }
                    for k in -15...15 { rect(363, Double(k) * 17 - 5, 4, 10, .coal) }
                    if take.tokens.indices.contains(j) && x < 1091 {
                        let hot = 1 - ease(88, 590, abs(x))
                        mask(box(-350, -245, 1104 - x, 490)) {
                            stamp(j, take.tokens[j].word, take.tokens[j].embedding, hot)
                        }
                    }
                }
            }

            let tooth = pitch / 16
            let rollRadius = 28 * tooth / tau
            let angular = progress * pitch / rollRadius
            for side in [1.0, -1.0] {
                for x in [-905.0, 906] {
                    place(x, side * (312 + rollRadius)) {
                        drum(rollRadius, 28, -side * angular, .lake)
                    }
                }
                let y = side * (382 + 15 * b.voice)
                rect(-683, y - 39, 1366, 78, .coal)
                rect(-663, y - 23, 1326, 46, .dusk)
                hatch(box(-648, y - 15, 1296, 31), 37, 7, .navy)
                for x in [-631.0, 632] { bolt(pt(x, y), 17, .sky, 0.82) }
            }
            rounded(box(-251, -699, 502, 301), 31, .coal)
            rect(-227, -538, 454, 122, .red)
            title("2003", .label, box(-103, -503, 206, 73), .ivory, 0.13)
            rounded(box(-307, 370, 614, 283), 26, .coal)
            rect(-266, 392, 532, 141, .ivory)
            impression(.embedding, box(-184, 410, 368, 111), .coal)
            for x in [-227.0, 227] { bolt(pt(x, 462), 18, .sky, -0.64) }
            for x in [-754.0, 754] {
                let h = 37 * b.tooth
                rounded(box(x - 61, -422 - h, 122, 844 + 2 * h), 43, .coal)
                rounded(box(x - 41, -401 - h, 82, 802 + 2 * h), 29, .dusk)
                rect(x - 32, -304, 64, 608, .sky)
                rect(x + 11, -304, 10, 608, .lilac)
                for y in [-359.0, 359] { bolt(pt(x, y), 26, .frost, angular) }
                rect(x - 22, -304 + 595 * frac(4 * progress), 7, 11, .red)
            }
        }

        // The seventh dot of HEAR opens onto the first night sky. Both
        // shots use the actual embedding value and share the camera.
        if f > 3.56 {
            let centre = pt(960, 540) + (aperture - stage).rotated(roll) * zoom
            let radius = 5.89 * zoom * snap(3.56, 3.83, f)
            let depth = 0.19 + 0.81 * ease(3.92, 4.21, f)
            circleMask(centre.x, centre.y, radius) {
                camera(pt(960, 540), centre, depth) { orrery(t) }
            }
        }
    }
}
