import CoreGraphics

extension Canvas {
    func current(_ t: Double, reverse: Bool) {
        let f = t - Interlude.current
        let r = InstrumentalBeat(t)
        let bar = f - (reverse ? 2 : 0)
        let net = Network.example
        let signal = reverse ? net.gradients : net.activations
        let flow = reverse ? 4 - bar * 2.29 : bar * 2.28
        let pull = ease(0.02, 0.81, f)
        let pan = sin(1.95 * f) * 48
        let roll = (reverse ? 1.0 : -1) * (0.13 - 0.08 * bar)
        let mode: Ink = reverse ? .red : .pearl

        gradient(.coal, .dusk, pt(803, 70), pt(1018, 893))
        moon(pt(1620 - 388 * f, 431), 444, reverse ? .violet : .wine, shadow: .navy)
        blocks(f * 114, 994, 0.62, .dusk, .lake, seed: 28102)
        blocks(f * 182, 1162, 0.98, .navy, .lilac, seed: 2401)
        rect(0, 0, 1920, 1080, .coal.alpha(0.26))

        func socket(_ k: Int, _ j: Int) -> CGPoint {
            let n = signal[k].count
            let step = 881.0 / Double(max(5, n))
            let y = Double(j) * step - 0.5 * Double(n - 1) * step
            return pt(171 + 397 * Double(k), 528 + y - 0.11 * pan * Double(k - 2))
        }
        let zoom = 0.929 + 0.15 * (1 - pull) + 0.07 * r.kick + 0.033 * r.strike
        camera(pt(960 + pan, 540), pt(960, 540), zoom, roll) {
            for k in 0..<signal.count {
                let x = socket(k, 0).x
                let first = socket(k, 0).y
                mast(x, first - 37, 1209, .coal)
                for j in signal[k].indices {
                    let p = socket(k, j)
                    rect(x - 139, p.y - 14, 278, 34, .coal)
                    line(p - pt(139, 0), p + pt(138, 0), 4, .lake)
                }
            }

            var sparks: [(CGPoint, Double, Ink)] = []
            for k in net.weights.indices {
                for (j, row) in net.weights[k].enumerated() {
                    for (i, w) in row.enumerated() {
                        let a = socket(k, i)
                        let e = socket(k + 1, j)
                        let h = 103 + 94 * abs(w)
                        let b = a + pt(86, h)
                        let c = e + pt(-86, h)
                        let u = flow - Double(k)
                        let active = bell(-0.125, 0.065, 0.935, 1.125, u)
                        let source = reverse ? net.gradients[k + 1][j] : net.activations[k][i]
                        let ink: Ink = w * source >= 0 ? mode : .iris
                        let factor = min(1, abs(w * source) * 2.4)
                        let pen = 2.4 + 2.5 * active + factor * 5.1
                        let wire = {
                            self.cubicTo(b, c, e)
                        }
                        path(.coal, pen + 7, a.x, a.y, wire)
                        path(Ink.lake.to(ink, active), pen, a.x, a.y, wire)
                        if 0...1 ~= u {
                            sparks.append((cubic(a, b, c, e, u), factor, ink))
                        }
                    }
                }
            }

            // Draw the travelling current above every crossing wire.
            for (p, power, ink) in sparks {
                disc(p, 14 + power * 15, .coal)
                disc(p, 10 + power * 12, ink)
                disc(p, 3 + power * 3, .glint)
            }
            for (k, layer) in signal.enumerated() {
                let on = ease(-0.068, 0.116, (flow - Double(k)) * (reverse ? -1 : 1))
                let nearest = max(0, 1 - abs(flow - Double(k)) * 1.67)
                for (j, value) in layer.enumerated() {
                    let pt = socket(k, j)
                    let z = 1 + 0.43 * nearest + 0.07 * r.strike
                    let c: Ink = value >= 0 ? mode : .iris
                    disc(pt, z * 39, .coal)
                    ring(pt, z * 32, 4, Ink.lake.to(c, on))
                    let size = 14 + 13 * min(1, 1.7 * abs(value))
                    disc(pt, z * size, Ink.dusk.to(c, on))
                }
            }
        }
        let y = reverse ? 189.0 : 882.0
        let x = 1548.0
        place(x, y, -0.074 + 0.14 * Double(reverse ? 1 : 0), 1 + 0.025 * r.kick) {
            if reverse {
                inscription(.chain, box(-227, -79, 454, 158))
                arrow(pt(268, 9), pt(229, 9), 14, .scarlet)
            } else {
                rect(-160, -89, 320, 178, .red)
                title("1986", .label, box(-123, -55, 246, 110), .ivory, 0.045)
            }
        }
        streaks(t, 88, 1371, .lilac.alpha(0.37), drop: 0.19)
    }
}
