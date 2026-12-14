import CoreGraphics

extension Canvas {
    func aisle(_ t: Double, _ lens: Lens, _ travel: Double, _ lost: Double) {
        let light = 1 - lost
        let bright = Ink.dusk.to(.pearl, light)
        let wall = Ink.coal.to(.lake, 0.76 * light)
        let rim = Ink.navy.to(.periwinkle, light)
        let end = 3850.0
        let offset = wrap(travel, 356)
        let far = lens.project(0, 0, end)
        let jolt = 0.022 * sin(t * 8) + 0.014 * cos(t * 4)
        let speed = 0.045 * sin(t * 3.5)
        let k = lens.focal / end

        rect(0, 0, 1920, 1080, .coal)

        func project(_ x: Double, _ y: Double, _ z: Double) -> CGPoint { lens.project(x, y, z) }

        func track(_ x: Double, _ y: Double, _ r: Double, _ h: Double, _ c: Ink) {
            polygon([project(x, y, 92), project(r, h, 92), project(r, h, end), project(x, y, end)], c)
        }
        track(-509, -344, 509, -344, wall)
        track(-509, 356, 509, 356, .coal.to(.navy, light))
        for i in -3...3 {
            let x = Double(i) * 86
            track(x, 356, x + 2, 356, wall)
            track(x, -344, x + 3, -344, .navy)
        }
        place(far, 0, k) {
            rect(-510, -344, 1020, 700, wall)
            rounded(box(-235, -289, 470, 651), 24, .coal)
            rounded(box(-209, -266, 418, 631), 16, .dusk)
            rounded(box(-182, -222, 364, 309), 12, .navy)
            rect(-174, -196, 348, 11, bright)
            rect(-112, -318, 225, 17, .red)
            rect(-209, 158, 418, 15, .red)
            rect(-3, -261, 6, 619, .coal)
        }

        for s in [-1.0, 1.0] {
            track(s * 490, -347, s * 490, 356, wall)
            track(s * 461, -333, s * 491, -222, .dusk.to(.coal, lost))
            track(s * 485, -214, s * 485, 64, .coal)
            track(s * 461, -230, s * 461, -222, rim)
            track(s * 487, 66, s * 487, 86, .wine)
            track(s * 489, 108, s * 489, 321, .coal)
            track(s * 463, 94, s * 393, 205, .dusk.to(.coal, lost))
            track(s * 397, 205, s * 295, 205, .lake.to(.navy, lost))
            track(s * 295, 205, s * 292, 284, .dusk.to(.coal, lost))
            track(s * 295, 284, s * 441, 303, .coal)
            track(s * 441, 303, s * 458, 355, wall)
            track(s * 221, 356, s * 271, 356, .dusk.to(.coal, lost * 0.94))
            track(s * 278, 356, s * 283, 356, .wine.alpha(0.9))
            track(s * 314, -264, s * 314, -252, .coal)
            track(s * 311, -252, s * 311, -248, rim)
        }

        for i in (0...11).reversed() {
            let z = 7 + Double(i) * 356 + offset
            if z > end || z < 46 { continue }
            let row = i - Int(floor(travel / 356))
            let stop = min(end, z + 326)
            let u = 1 - ease(z / end, z / end + 0.19, lost * 1.20)
            let lit = Ink.dusk.to(.glint, u)
            let size = lens.focal / z

            for s in [-1.0, 1.0] {
                let x = s * 490
                polygon(
                    [
                        project(x, -198, z + 9), project(x, 45, z + 9), project(x, 45, stop),
                        project(x, -198, stop),
                    ], .dusk)
                let shift = wrap(t * 1009 + Double(row) * 53, 231)
                polygon(
                    [
                        project(x, -178, z + 35 + shift), project(x, -119, z + 35 + shift),
                        project(x, -119, z + 78 + shift),
                        project(x, -178, z + 78 + shift),
                    ], .violet.alpha(0.56))
                line(project(x, -44, z + 10), project(x, -44, stop), 5 * size, .lake)
                polygon(
                    [
                        project(x, -214, z), project(x, -214, z + 26), project(x, 99, z + 26),
                        project(x, 99, z),
                    ], wall)

                // Fluorescent tubes, including their double reflection on the floor.
                for (r, c) in [(211.0, Ink.navy), (225.0, lit)] {
                    polygon(
                        [
                            project(s * r, -343, z + 18), project(s * (415 - r + 102), -343, z + 18),
                            project(s * (415 - r + 102), -343, stop - 6), project(s * r, -343, stop - 6),
                        ], c)
                }
                polygon(
                    [
                        project(192 * s, 356, z + 18), project(212 * s, 356, z + 18),
                        project(212 * s, 356, stop - 6),
                        project(192 * s, 356, stop - 6),
                    ], lit.alpha(0.18))
                line(project(464 * s, 102, z), project(394 * s, 204, z), 5 * size, .coal)
                line(project(394 * s, 206, z), project(295 * s, 206, z), 4 * size, .navy)
                let pivot = project(314 * s, -259, z + 98)
                place(pivot, jolt + speed * s, lens.focal / (z + 98)) {
                    rect(-11, -8, 22, 24, .coal)
                    rect(-4, 9, 8, 67, .navy)
                    rect(-3, 9, 3, 57, rim)
                    ring(0, 91, 24, 9, .coal)
                    ring(0, 91, 24, 5, row.isMultiple(of: 3) ? .red : rim)
                }
                if (row - 1).isMultiple(of: 3) {
                    let p = project(286 * s, -342, z)
                    place(p, 0, size) {
                        rect(-8, 0, 16, 699, .coal)
                        rect(-5, 0, 8, 699, wall)
                        rect(1, 0, 3, 699, rim)
                        rect(-12, 66, 24, 23, .red)
                        rect(-13, 481, 26, 44, .navy)
                        rect(-13, 680, 26, 20, .coal)
                    }
                }
            }
        }
    }

    private func fadeType(
        _ s: String, _ r: CGRect, _ age: Double, _ life: Double, _ c: Ink, face: Typeface = .headline,
        entry: Double = 0.34
    ) {
        if age < 0 { return }
        pieces(s, face, r, c, 0.004) { i, _ in
            let u = Double(i)
            let show = snap(0.016 * u, 0.13 + 0.016 * u, age)
            let lose = ease(life - 0.42 + 0.054 * u, life + 0.071 * u, age)
            let noise = 0.25 * Score.pulse(age - u * 0.04, phase: 0, interval: 0.125, fall: 18)

            return (
                pt(0, r.height * (entry * (1 - show) + lose * 0.18)), 0.07 * lose, 1,
                (1 - lose) * (1 - lose) * (1 - noise) * show
            )
        }
    }

    // The first reach folds back under its own weight. She takes another
    // breath in the portrait and the second reach is underway before the cut.
    private func carriagePose(_ t: Double, _ line: PowerPhrase) -> Pose {
        let start = line.losing
        let power = line.power
        let phrase = t - start
        let fall = t - power
        var p = Pose(t)

        if line == .first {
            let gather = bell(-0.10, 0.59, 0.61, 1.46, phrase)
            p.extend(t) { time in
                let lift = bell(-0.03, 0.71, 0.73, 1.48, time - start)
                let loss = time - power
                return 0.43 + 0.185 * lift - 0.365 * ease(-0.095, 0.76, loss)
                    + 0.054 * ease(0.73, 1.15, loss)
            }
            p.slump = 0.13 - 0.23 * gather + 0.81 * ease(-0.29, 0.79, fall)
            p.beatWings(t) {
                0.51 + 0.15 * bell(-0.10, 0.59, 0.61, 1.46, $0 - start) - 0.77 * ease(-0.17, 1.03, $0 - power)
            }
            p.tilt = 0.062 * gather - 0.176 * ease(-0.44, 0.81, fall)
            p.lid = 1 - 0.32 * ease(0.79, 1.55, phrase)
            p.lid *= 1 - ease(0.26, 0.74, fall)
            p.drift = 0.29 - 0.24 * ease(0.53, 2.56, phrase)
        } else {
            let inhale = ease(-0.49, 0.39, phrase)
            p.extend(t) { time in
                let phase = time - start
                let loss = time - power
                return 0.11 + 0.805 * ease(-0.49, 0.82, phase)
                    - 0.18 * ease(0.89, 1.64, phase) - 0.656 * ease(0.018, 0.99, loss)
                    + 0.038 * ease(0.96, 1.37, loss)
            }
            p.slump = 0.69 - 0.8 * inhale + 1.13 * ease(-0.21, 0.95, fall)
            p.beatWings(t) {
                -0.23 + 0.93 * ease(-0.22, 0.88, $0 - start) - 0.97 * ease(-0.084, 1.23, $0 - power)
            }
            p.tilt =
                -0.084 + 0.18 * inhale - 0.11 * ease(0.68, 1.35, phrase)
                - 0.184 * ease(-0.12, 0.94, fall)
            p.lid = 0.87 + 0.13 * ease(0, 0.57, phrase) - 0.36 * ease(-0.29, 0.38, fall)
            p.lid *= 1 - ease(0.35, 0.74, fall)
            p.drift = 0.09 + 0.25 * ease(-0.08, 0.92, phrase) - 0.29 * ease(-0.08, 1.1, fall)
        }
        p.gaze = -3.9 + 3.16 * ease(-0.62, -0.29, fall)
        p.lookDown = -1.4 + 10.8 * ease(-0.61, 0.06, fall)
        p.worry = 0.36 + 0.48 * ease(-0.57, 0.39, fall)
        p.glow = 0.89 * (1 - ease(-0.83, 0.68, fall))
        p.air = 0.45 + 0.335 * bell(-0.2, 0.9, 1.13, 2.73, phrase)
        p.gesture = .reach(0.42 - 0.41 * ease(0.09, 0.94, phrase) + 0.58 * ease(-0.02, 0.72, fall))
        p.sing(0.94)
        return p
    }

    func inhale(_ t: Double) {
        let elapsed = t - PowerPhrase.oh
        let focus = pt(964, 476 + 11 * sin(t * 3.4))
        gradient(.navy, .coal, pt(0, 0), pt(0, 1080))
        moon(focus, 565, .wine, shadow: .coal)
        var p = Pose(t)
        let turn = ease(PowerPhrase.im - 0.13, PowerPhrase.second.losing + 0.035, t)
        let breath = ease(42.86, 43.46, t)
        p.lid = ease(42.88, 43.27, t) * (1 - 0.13 * turn)
        p.turn = -0.21 + 0.36 * breath - 0.57 * turn
        p.nod = 0.86 - 1.38 * breath + 0.18 * turn
        p.tilt = 0.054 * cos(3.4 * t) - 0.072 * turn
        p.gaze = 3.2 - 7.1 * ease(43.34, 43.56, t)
        p.lookDown = 6 * (1 - breath) - 1.4 * turn
        p.glow = 0.41
        p.tension = 0.14 + 0.18 * ease(43.2, 43.77, t)
        p.worry = 0.61 + 0.34 * ease(43.41, 44.04, t)
        p.yaw = -0.23 * (1 - breath) - 0.564 * turn
        p.sing()
        p.air = 0.92
        illuminated(0.17 + 0.24 * (1 - p.lid), 0.17, 3024 - elapsed * 3218) {
            camera(pt(0, 329), pt(950 + 106 * turn, 552 - 116 * turn), 2.38 - 0.67 * elapsed, 0.027) {
                drawPortrait(p)
            }
        }
        word("Oh", .voice, box(103, 282, 324, 237), .ivory, elapsed)
        word("I’m", .voice, box(1569, 554, 260, 129), .ivory, t - PowerPhrase.im)
        reflections(t - PowerPhrase.first.losing, 573, 0.26)
    }

    func losingPower(_ t: Double, _ line: PowerPhrase) {
        let first = line == .first
        let f = t - PowerPhrase.first.losing
        let kick = Score.swell(t)
        let down = ease(40.47, 42.94, t)
        let lift = ease(PowerPhrase.second.losing - 0.022, PowerPhrase.second.losing + 0.271, t)
        let hush = ease(45.58, 47.24, t)
        let drift = ease(40.02, 42.99, t)
        let focus = pt(1166 + 21 * sin(t * 2.4) + 112 * drift, 489 + 42 * drift)
        let empty = down * (1 - 0.74 * lift) + 0.74 * hush
        let lens = Lens(focus: focus, focal: 666 + 80 * drift + 11 * kick)
        aisle(t, lens, 424 * f, empty)
        let drawNear = ease(PowerPhrase.second.losing - 0.32, PowerPhrase.second.power + 0.21, t)
        let position = first ? pt(1294 + 44 * drift, 536 + 21 * drift) : pt(1301 + 74 * hush, 472 + 95 * hush)
        let zoom = first ? 0.66 + 0.18 * drift + kick * 0.006 : 1.36 + 0.25 * drawNear + 0.93 * hush
        let shade = first ? 0.10 + down * 0.63 : 0.16 + hush * 0.81
        let p = carriagePose(t, line)

        if first {
            camera(pt(310, 668), position, zoom, 0.015) {
                oval(419, 1338, 307, 32, .coal.alpha(0.54))
                oval(261, 1335, 112, 11, .coal.alpha(0.8))
            }
        }
        illuminated(shade, 0.09 * (1 - hush), 2659 - wrap(t * 1334, 3420)) {
            camera(first ? pt(310, 668) : pt(323, 281), position, zoom, first ? 0.015 : -0.029) {
                profileView(p)
            }
        }
        let start = line.losing
        let power = line.power
        let x = first ? 97.0 : 124
        place(0, 0, first ? -0.036 : -0.02) {
            let dim = bell(start, start + 0.11, power + 0.61, power + 1.02, t)
            gradient(.coal.alpha(0.68 * dim), .coal.alpha(0), pt(333, 438), pt(1117, 387))
            mask(box(0, 130, 1050, 363)) {
                if first {
                    fadeType("LOSING", box(x, 257, 797, 226), t - start, 2.17, .ice)
                } else {
                    fadeType("losing", box(x + 24, 259, 517, 191), t - start, 2.17, .lilac, face: .voice)
                }
            }
            mask(box(0, 500, 1092, 384)) {
                fadeType(
                    "POWER", box(x, 508, first ? 797 : 685, first ? 278 : 242), t - power,
                    first ? 1 : 1.38, first ? .red : .ivory, entry: first ? 0.34 : -0.21)
            }
        }

        if t > 46.66 {
            let q = ease(46.67, 47.012, t)
            rect(0, 0, 1920, 1080, .coal.alpha(q))
            if t > 47.012 {
                let u = ramp(47.012, 48.06, t)
                let flash = Score.pulse(t, phase: 47.044, interval: 0.125, fall: 24)
                place(960, 528, 0, 0.76 + 9.8 * pow(u, 5)) {
                    lamp((0.35 + 0.65 * u + 0.11 * flash) * snap(0, 0.17, u))
                }
                rect(0, 0, 1920, 552 * (1 - u), .coal)
                rect(0, 1080 - 552 * (1 - u), 1920, 552 * (1 - u), .coal)
            }
        }
    }
}
