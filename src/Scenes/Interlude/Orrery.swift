import CoreGraphics

extension Canvas {
    private func brass(_ center: CGPoint, _ radius: Double, _ n: Int, _ a: Double, _ c: Ink) {
        ring(center, radius, 3, c)
        ring(center, radius - 39, 1.4, c)
        for i in 0..<n {
            let major = i.isMultiple(of: 6)
            let d = dir(a + tau * Double(i) / Double(n))
            line(center + d * (radius - 5), center + d * (radius - (major ? 39 : 17)), major ? 5 : 2, c)
            if major { disc(center.x + d.x * (radius - 52), center.y + d.y * (radius - 52), 3.6, c) }
        }
    }

    func orrery(_ t: Double) {
        let f = t - Interlude.orrery
        let beat = PrintBeat(t)
        let flight = ease(0, 3.78, f)
        let align = ease(6.09, 7.91, f)
        let rotation = 1.76 * flight + 1.04 * ease(2.4, 6.26, f) + 0.13 * f
        let fall = sin(1.44 * f)
        let pole = pt(960 - 52 * fall, 552 + 85 * cos(1.14 * f))
        let width = 284 + 12 * ease(3.8, 5.71, f) + 31 * (1 - flight) + 13 * beat.kick
        let orbit = Orbit(
            center: pole, yaw: rotation - 0.72, pitch: 0.91 + 0.61 * fall, radius: width, distance: 7.5)
        let lineHeight = 554.0
        let wave = bell(0, 0.5, 5.97, 7.53, f)
        let sky: Ink = Ink.coal.to(.dusk, 0.33 + 0.12 * beat.voice)
        gradient(.coal, sky, pt(0, 212), pt(0, 959))
        firmament(f, pole, rotation * 0.37, 0.012 + 0.073 * beat.tooth, 1 - align)
        let turn = rotation + 0.44 * f
        let clock = pt(1543 - 943 * ease(2.29, 4.43, f), 323 + 136 * fall)
        let scale = 1.21 + 0.16 * sin(f * 1.81) + 0.046 * beat.voice
        place(clock, -0.14 * turn, scale) {
            let c = Ink.lake.alpha(0.77 * wave)
            brass(.zero, 611, 168, -0.34 * turn, c)
            brass(.zero, 519, 120, 0.34 * turn, c)
            for i in 0..<12 {
                let theta = Double(i) * tau / 12
                let p = dir(theta) * 419
                place(p, theta + .pi / 2) {
                    text(String(i == 9 ? 12 : (i + 3) % 12), .label, 61, 0, 19, c, 0.5)
                }
            }
            for a in [turn, turn * 0.52] {
                let p = dir(a)
                arrow(.zero, p * 551, 24, c)
                line(p * -112, .zero, 19, c)
            }
            for r in [24.0, 77, 101] { ring(0, 0, r, 4, c) }
        }

        let tokens = take.tokens
        let weights = tokens.indices.map { ease(3.95 + Double($0) * 0.149, 4.6 + Double($0) * 0.149, f) }
        let skyPoints = zip(tokens, weights).map { $0.point + $0.offset * $1 }
        let projected = skyPoints.map(orbit.project)
        let depth = skyPoints.map { orbit.view($0).z }
        let order = depth.indices.sorted { depth[$0] < depth[$1] }
        let made = min(8, 0.04 + 2.13 * f)

        func follow(_ u: Double) -> CGPoint {
            let start = min(7, max(0, Int(u)))
            let v = ramp(0, 1, u - Double(start))
            let a = projected[start]
            let b = projected[start + 1]
            let d = b - a
            let control = pt(-d.y, d.x) * ((0.051 + 0.17 * sin(f * 2.2 + Double(start + 1))) * (1 - align))

            return a.to(b, v) + control * (2 * v * (1 - v))
        }

        let weighted = (follow(made - 0.45) + follow(made + 0.45) + follow(made) * 2) * 0.25
        let watch = weighted.to(projected[6], ease(3.64, 4.57, f))
        let bias = pt(911 + 214 * sin(1.7 * f), 545 - 79 * fall) - watch
        let pan = bias * (0.74 - 0.09 * ease(3.92, 4.98, f))
        let locations = projected.map { $0 + pan }
        let rail = locations.indices.map { pt(136 + Double($0) * 206, lineHeight) }
        let ends = locations.indices.map { i in
            locations[i].to(rail[i], ease(5.84 + 0.062 * Double(i), 7.00 + 0.044 * Double(i), f))
        }

        // Constellation is connected in lyric order. A red thread ties the
        // changing positions to the same words before they fall into line.
        let ordered = ease(7.18, 7.57, f)
        var pen = ends[0]
        for j in 1...8 {
            let a = ends[j - 1]
            let b = ends[j]
            let length = ramp(Double(j - 1), Double(j), made)
            let d = b - a
            let c = pt(-d.y, d.x) * ((0.051 + 0.17 * sin(f * 2.2 + Double(j))) * (1 - align))
            let m = a.to(b, 0.5) + c
            path(.lake.alpha(0.51), 2.1, a.x, a.y) { quadTo(m, b) }
            if length > 0 {
                let l = a.to(m, length)
                let v = l.to(m.to(b, length), length)
                path(.red, 4.1 + 2.56 * beat.voice, a) { quadTo(l, v) }
                pen = v
            }
        }

        let out = bell(3.84, 4.14, 5.86, 6.71, f)
        if out > 0 {
            for j in order {
                let p = orbit.project(tokens[j].point) + pan
                let q = ends[j]
                ring(p, 14, 3, .lilac.alpha(out))
                let d = q - p
                let length = hypot(d.x, d.y)
                if length > 61 {
                    arrow(p, q - d * (33 / length), 17, .iris.alpha(out))
                }
            }
        }

        for j in order {
            let p = ends[j]
            let near = 1 + 0.11 * depth[j] * (1 - align)
            let hot = j == 6
            let gloss = Score.hit(f, Double(j) * 0.475, 4.97)
            let lit = snap(Double(j) * 0.47 - 0.097, Double(j) * 0.47 + 0.27, f)
            let single = bell(-0.21, -0.019, 0.36, 0.56, f - Double(j) * 0.47)
            let size = (hot ? 47.0 : 30.0) * near * (1 + 0.24 * beat.voice + 0.41 * gloss + single * 0.38)
            let ink = Ink.sky.to(hot ? .scarlet : .ivory, lit)
            let radius = size * (0.65 + 0.35 * lit)
            disc(p, radius + 7, .coal)
            ring(p, radius, 2.61, ink)
            if gloss > 0.004 {
                ring(p, radius + 132 * (1 - gloss), 3.3, ink.alpha(gloss))
            }
            if hot {
                disc(p, radius - 7, .red)
                let q = bell(3.87, 4.81, 5.81, 6.56, f)
                if q > 0 {
                    let radius = 142 + q * 116
                    for i in tokens[j].embedding.indices {
                        let x = tokens[j].embedding[i] + tokens[j].position[i] * weights[j]
                        let d = dir(tau * Double(i) / Double(DecoderTake.width) + rotation)
                        let tip = p + d * (radius + 45 * x)
                        let c = Ink.lilac.alpha(q)

                        line(p + d * radius, tip, 6, c)
                        ring(tip, 11, 3, c)
                        disc(tip, 5.1, .ivory.alpha(q))
                    }
                    ring(p, radius, 3.5, .red.alpha(q))
                }
            }
            star(p, 0.87 * radius, hot ? .ivory : ink, 0.25 * f)
            let trail = weights[j]
            let x = 0.087 * (1 - align) * sin(0.82 * f + Double(j))
            let y = (j % 2 == 0 ? -1.0 : 1.0) * (radius + 88 + 13 * single)
            let a = max(ordered, single, hot ? bell(4.31, 4.52, 6.18, 6.87, f) : 0) * ease(0, 0.046, f)

            if a > 0.01 {
                let tag = pt(min(1620, max(301, p.x)), min(920, max(145, p.y + y))).to(p, ordered)
                place(tag.x, tag.y + ordered * y, x, (hot ? 1.29 : 0.95) + 0.91 * a * (1 - align)) {
                    let token = take.tokens[j].word
                    let w = textCache.line(token, .voice).width * 0.54
                    rect(-w / 2 - 18, -40, w + 36, 78, .coal.alpha(0.9 * a))
                    text(token, .voice, 69, 0, 18, (hot ? Ink.scarlet : Ink.ivory).alpha(a), 0.5)
                }
            }

            if trail > 0.01 && ordered > 0.01 {
                let age = ease(0.01, 0.88, trail) * ordered
                let c = Ink.red.alpha(age)
                let pos = pt(p.x, p.y - y * 0.89)
                disc(pos, 22 * age, c)
                text(String(j + 1), .label, 30, pos.x, pos.y + 11, .ivory.alpha(age), 0.5)
            }
        }
        if f < 4.38 {
            let p = pen
            let size = 0.38 * (1 - ease(3.74, 4.32, f))
            if size > 0 {
                place(p, 0.57 * fall, size) { moth(0.49 + 0.79 * sin(f * 24.2), 0.16, .ivory) }
            }
        }
        if out > 0 {
            place(1558, 139 - 243 * (1 - out), 0.073 * (1 - align)) {
                inscription(.position, box(-241, -51, 482, 102))
                star(pt(-276, 0), 18, .red)
            }
        }
    }
}
