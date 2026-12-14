import CoreGraphics

extension Canvas {
    func glass(_ r: CGRect, _ shift: Double) {
        for i in 0..<5 {
            let v = Double(i)
            let x = wrap(shift + 167 * v * v, r.width + 1228) - 732 + r.minX
            let h = r.height
            let w = [47.0, 179, 18, 111, 29][i]

            polygon(
                [pt(x, r.minY), pt(x + w, r.minY), pt(x + w - 0.47 * h, r.maxY), pt(x - 0.47 * h, r.maxY)],
                .pearl.alpha(i == 1 ? 0.14 : 0.08))
        }
    }

    // A handful of large drops slide in bursts. Small drops stay pinned
    // against the side window while the lights move behind the glass.
    func condensation(_ f: Double, _ strength: Double, clear: CGPoint? = nil) {
        for j in 0..<167 {
            let id = 29 * j + 1949
            let seed = randomUnit(id)
            let speed = pow(seed, 4)
            let clock = f * (0.087 + 0.19 * seed) + randomUnit(id + 2)
            let phase = frac(clock)
            let slide = 36 * speed * ease(0.26, 0.72, phase)
            let fall = Double(Int(clock)) * 36 * speed + slide
            let r = 1.34 + 4.8 * speed
            let y = wrap(randomUnit(id + 7) * 1340 + fall + f * speed * 41, 1340) - 66
            let x = randomUnit(id + 3) * 2023 - 53 - 0.136 * fall
            let glimmer = 0.42 + 0.36 * cos(0.71 * f + x * 0.006)
            let mask = clear.map { ease(184, 399, hypot(x - $0.x, y - $0.y)) } ?? 1
            let alpha = strength * (0.28 + 0.62 * speed) * mask
            let c = Ink.pearl.alpha(alpha * glimmer)
            let streak = r + slide * 0.56 * (1 - ease(0.74, 1, phase))

            if speed > 0.79 {
                path(.ice.alpha(alpha * 0.18), 1.47, x, y) {
                    quadTo(x + 1.3, y - 73, x + 19, y - 151 * speed)
                }
            }
            oval(x, y, r * 0.92, r * 1.12, .coal.alpha(0.42 * alpha))
            shape(c, x - r, y) {
                quadTo(x - 0.47 * r, y + r * 1.51, x + r, y)
                quadTo(x + 0.33 * r, y + 2 * r, x - r, y)
            }
            path(c, 0.39 + r * 0.11, x - 0.7 * r, y) {
                quadTo(x - r * 0.55, y - r * 1.14, x + 1.08, y - streak)
            }
            disc(x - r * 0.26, y - 0.5 * r, r * 0.321, .glint.alpha(alpha * 0.86))
        }
    }

    // A carriage lamp illuminates only the painted figure. Draw the whole
    // cutout first, so a shadow never accumulates at overlapping edges.
    func illuminated(
        _ shade: Double, _ warm: Double = 0, _ shaft: Double? = nil,
        _ draw: () -> Void
    ) {
        scope {
            context.beginTransparencyLayer(auxiliaryInfo: nil)
            draw()
            context.setBlendMode(.sourceAtop)
            rect(0, 0, 1920, 1080, .navy.alpha(shade))
            gradient(.blue.alpha(shade * 0.24), .coal.alpha(shade * 0.63), pt(1121, 260), pt(1081, 1080))
            if warm > 0 {
                gradient(.petal.alpha(warm * 0.69), .petal.alpha(0), pt(1624, 139), pt(1047, 674))
            }
            if let x = shaft {
                // Keep window streaks sharp. Light projected onto fabric has
                // a broad penumbra and picks up the warmth of the carriage.
                let lamp = Ink.glint.to(.skin, sat(warm * 3.6))
                let stops: [Ink] = [
                    lamp.alpha(0), lamp.alpha(0.138), lamp.alpha(0.17), lamp.alpha(0),
                    .navy.alpha(shade * 0.61), .navy.alpha(0),
                ]
                if let band = CGGradient(
                    colorSpace: Ink.space,
                    colorComponents: stops.flatMap { [$0.r, $0.g, $0.b, $0.a] },
                    locations: [0, 0.095, 0.23, 0.374, 0.53, 1], count: stops.count)
                {
                    context.concatenate(CGAffineTransform(a: 1, b: 0, c: -525 / 1080, d: 1, tx: x, ty: 0))
                    context.drawLinearGradient(band, start: pt(-86, 0), end: pt(1228, 0), options: [])
                }
            }
            context.endTransparencyLayer()
        }
    }

    func reflections(_ t: Double, _ pos: Double, _ intensity: Double) {
        let u = wrap(t * 1282, 2920) - 420
        let dy = 12 * sin(t * 5.2)
        for i in -2...2 {
            let v = u + 226 * Double(i)
            let k = dy + pos + 18 * Double(i)
            let c = Ink.pearl.alpha(intensity * 0.32)
            rect(v, k, 175, 24, c)
            rect(v, k + 33, 171, 8, c)
            rect(v, k + 46, 202, 3, c)
        }
    }
}
