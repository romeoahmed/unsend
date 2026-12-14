import Darwin

extension Canvas {
    func trace(_ t: Double) {
        let f = t - VocalChop.i[0]
        let b = VocalChop(t, t < VocalChop.need[0] ? VocalChop.i : VocalChop.need)
        let touch = ease(0.81, 2.76, f)
        let close = ease(1.58, 2.25, f)
        let snapBack = ease(3.29, 3.95, f)
        let stumble = 0.31 * b.attack + 0.63 * b.hat
        let mark = bell(1.87, 2.08, 2.96, 3.2, f)
        let ink = Ink.lake.to(.navy, 0.40 * touch)

        gradient(ink, .navy, pt(247, 795), pt(1675, 112))
        let hl = pt(562 + 271 * touch, 458 - 46 * sin(2.61 * f))
        let r = 328 + 24 * b.attack + 91 * touch
        disc(hl, r, .red)
        for j in 1...4 {
            let h = Double(j)
            ring(hl, r + 64 * h + 38 * stumble, j == 3 ? 6 : 2, .red.alpha(0.85 - 0.12 * h))
        }
        for j in 0..<22 {
            let x = Double(j) * 107 - wrap(176 * f, 107)
            rect(x, 917, 52, 6, .lilac)
            rect(x + 66, 917, 24, 6, .lilac)
        }
        rect(0, 934, 1920, 3, .lilac)
        let body = pt(279, 632)
        let anchor = body.to(pt(208, 284), close)
        let target = pt(1194 + 156 * close + 62 * cos(f * 2.21), (454 + 71 * close) + 33 * sin(f * 2.31))
        let swell = Score.swell(t, phase: VocalChop.i[0])
        let z = 0.609 + 0.052 * f + 0.982 * close + 0.023 * swell
        var p = Pose(t)
        p.drift = 0.19 + 0.17 * touch
        p.beatWings(f) { 0.26 * sin(4.5 * $0) - 0.05 + 0.31 * ease(0.81, 2.76, $0) }
        p.air = 0.49 + 0.39 * touch
        p.gaze = -0.8 + 1.1 * ease(2.13, 2.49, f)
        p.sing()
        p.tension = 0.72 * touch
        p.tilt = 0.123 - 0.21 * ease(1.28, 2.93, f)
        p.blink(124.91, 0.23)
        p.blink(127.36, 0.04)

        func reach(_ t: Double) -> Double {
            0.11 + 0.918 * ease(0.81, 2.62, t) - 0.64 * ease(3.29, 3.95, t)
        }
        p.extend(f, reach)
        p.gesture = .point
        p.glow = 0.71
        let tip = target + (p.fingertip - anchor) * z
        let lx = mix(hl.x, 655, close)
        let lx0 = lx - 367 + 96 * touch
        if close < 1 {
            let s = 1 - close
            place(hl.x - 76 * close, hl.y, 0.059 * sin(f * 3.01), s + 0.023 * stumble) {
                let r = box(-124, -257, 248, 514)
                title("I", .voice, r, .ivory)
                contour("I", .voice, r.offsetBy(dx: -38 * b.attack, dy: 0), .coal, 5)
            }
        }
        if close > 0.051 {
            let u = bell(1.53, 2.18, 3.1, 3.72, f)
            let pos = pt(hl.x - 69, hl.y)
            for j in 0..<5 {
                let a = Double(j) * tau / 5 - 0.13 * f
                let v = pos + dir(a) * r
                path(.ivory.alpha(u), 3, pos.x, pos.y) {
                    quadTo(hl.x + 194 * cos(a), hl.y + 142 * sin(a), v.x, v.y)
                }
            }
        }

        // Two successive impressions answer the clipped vowel. Fade each
        // one before it settles against the clean outline of the figure.
        for j in [2, 1] {
            let lag = Double(j)
            let phase = f - 0.112 * (lag - 1)
            let echo = bell(0.018, 0.489, 1.071, 1.771, phase)
            let opacity = ease(0.14, 0.62, echo)

            if opacity == 0 { continue }
            var old = p
            old.extend(f - 0.193 * lag * echo, reach)
            old.wings -= 0.12 * lag * echo
            let shift = pt((143 + 34 * swell) * echo * lag, 7 * lag * echo)
            let ink: Ink = j == 1 ? .dusky : .coal
            solid(ink.alpha(opacity)) {
                camera(anchor, target + shift, z) { profileView(old) }
            }
        }

        if t >= VocalChop.need[0] {
            let wordTime = t - VocalChop.need[0]
            let ink: Ink = .ivory
            let frame = box(lx0 - 204, hl.y - 154, 684, 266)
            if wordTime < 1.07 {
                let fade = 1 - ease(0.852, 1.043, wordTime)
                pieces("NEED", .headline, frame, ink.alpha(fade), 0.03) { j, _ in
                    let age = wordTime + 0.032 - Double(j) * 0.113
                    let on = snap(0, 0.31, age)
                    return (
                        pt(0, -182 * (1 - on) + 11 * sin(t * 8 + Double(j))), 0.27 * (1 - on),
                        0.91 + 0.09 * on, on
                    )
                }
            }

            if wordTime > 1.001 {
                word("you", .voice, box(hl.x - 328, hl.y - 149, 412, 267), .ivory, wordTime - 1.001, 0.122)
            }
            let start = pt(lx0 - 137, hl.y + 149)
            let end = start.to(tip, snap(0, 0.66, wordTime))
            let opening = snap(0, 0.11, wordTime)
            let control = end.to(start, 0.42) + pt(-14, 168 * (1 - mark) + 34 * sin(f * 8))
            path(.silk, 6, start) { quadTo(control, end) }
            disc(end, (20 + 9 * stumble) * opening, .ivory)
            ring(end, 32 * opening, 3, .coal)
        }
        camera(anchor, target, z) { profileView(p) }
        if snapBack > 0 {
            let v = 1392 * snapBack
            rect(0, 0, 1920, v * 0.39, .coal)
            rect(0, 1080 - v * 0.39, 1920, v * 0.39, .coal)
        }
    }
}
