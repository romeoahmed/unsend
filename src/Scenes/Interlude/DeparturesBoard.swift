import CoreGraphics

extension Canvas {
    // One Solari-style split flap. First the top leaf falls away and
    // reveals the new upper half, then its reverse lands on the bottom half.
    func flap(_ old: String, _ new: String, _ phase: Double, _ colour: Ink) {
        let upper = box(-47, -72, 94, 71)
        let lower = box(-47, 1, 94, 71)

        func leaf(_ token: String, _ top: Bool, _ dim: Double = 0) {
            let r = top ? upper : lower
            mask(r) {
                let c = top ? Ink.dusk : Ink.navy
                rounded(box(-47, -72, 94, 144), 6, c.to(.coal, dim))
                if token != " " && !token.isEmpty {
                    let letter = textCache.line(token, .headline)
                    let width = min(73, 106 * letter.bounds.width / letter.bounds.height)
                    fit(letter, box(-width * 0.5, -53, width, 106), colour.to(.coal, dim))
                }
                rect(-47, top ? -72 : 69, 94, 3, .lake.alpha(0.51))
            }
        }
        rect(-50, -75, 100, 150, .coal)
        leaf(new, true)
        leaf(phase >= 1 ? new : old, false)
        if phase < 1 && old != new {
            let s = cos(.pi * phase)
            if abs(s) > 0.004 {
                scope {
                    context.scaleBy(x: 1, y: abs(s))
                    leaf(s >= 0 ? old : new, s >= 0, 0.79 * (1 - abs(s)))
                }
            }
        }

        for side in [-1.0, 1.0] {
            rect(side * 44 - 4, -9, 8, 18, .coal)
            rect(side * 44 - 2, -7, 4, 13, .sky)
        }
    }

    func board(
        _ text: String, _ t: Double, _ tint: Ink = .ivory, _ delay: Double = 0.036,
        _ start: String = " ", _ duration: Double = 0.39, _ cycle: Bool = true
    ) {
        let slots = Array(text)
        let old = Array(start)
        let dx = 0.5 * Double(slots.count - 1)
        for i in slots.indices {
            let age = t - delay * Double(i)
            let phase = ramp(0, duration, age)
            let line = String(slots[i])
            let previous = old.indices.contains(i) ? String(old[i]) : " "

            place((Double(i) - dx) * 100, 0) {
                if !cycle {
                    flap(previous, line, phase, tint)
                } else if phase <= 0 || phase >= 1 {
                    let token = phase > 0 ? line : previous
                    flap(token, token, 1, tint)
                } else {
                    let n = Int(phase * 3)
                    let numbers = ["0", "1", "3", "5", "7", "8", "9", "2", "4", "6"]
                    let a = n == 0 ? previous : numbers[(i + n - 1) % 10]
                    let b = n == 2 ? line : numbers[(i + n) % 10]
                    flap(a, b, frac(phase * 3), tint)
                }
            }
        }
    }

    func platformBoard(_ t: Double) {
        let f = t - Interlude.departures
        let voice = PrintBeat(t)
        let near = ease(0, 0.931, f)
        let forward = ease(1.26, 2, f)
        let scale = (0.825 + 0.12 * near) * (1 + 0.023 * voice.kick + 0.025 * voice.tooth)
        let k = scale * pow(2.87, forward)
        let z = 0.093 - 0.134 * near + 0.041 * forward

        rect(0, 0, 1920, 1080, .navy)
        blocks(f * 278, 1233, 1.39, .coal, .iris, seed: 824)
        for i in -2...8 {
            let x = Double(i) * 325 - 68 * f
            rect(x, 0, 37, 1166, .coal)
            line(pt(x, 473), pt(x + 397, 0), 23, .coal)
        }
        let origin = pt(211 * (1 - near) - 377 * forward, 40 + 237 * forward)
        camera(origin, pt(960, 536), k, z) {
            for x in [-708.0, 701] {
                rect(x - 21, -1231, 42, 964, .coal)
                rect(x - 11, -1147, 9, 830, .lake)
            }
            rounded(box(-962, -451, 1924, 904), 51, .coal)
            rounded(box(-937, -437, 1874, 861), 38, .lake)
            rounded(box(-927, -428, 1854, 836), 31, .coal)
            rect(-894, -401, 1788, 112, .ivory)
            rect(-132, -400, 767, 110, .red)
            title("NIGHT EXPRESS", .label, box(-836, -377, 564, 66), .coal, 0.114)
            title("UNSENT", .headline, box(-71, -379, 647, 69), .ivory, 0.053)
            arrow(pt(711, -346), pt(828, -346), 34, .coal)
            let rows = ["2003  WORDS    03", "2017  YOU      07", "2018  ?        01", "                 "]
            for (i, s) in rows.enumerated() {
                let y = Double(i) * 161 - 190
                let age = f - 0.091 * Double(i)
                place(0, y) {
                    if i < 3 {
                        board(s, age, i == 2 ? .scarlet : .ivory, 0.016, " ", 0.287)
                    } else {
                        board(s, age + 0.23, .ivory, 0.015, "                 ", 0.19)
                    }
                }
            }

            let reveal = ease(1.26, 1.59, f)
            let edge = 405 - 361 * reveal
            mask(box(-872, edge, 1744, 405 - edge)) {
                rect(-874, edge, 1748, 370, .coal)
                for i in 0..<6 {
                    place(-627 + 100 * Double(i), 279 - 10 * reveal) {
                        // Each flap lands on the face that starts the next turn.
                        let spin = max(0, f - 1.26 - 0.016 * Double(i)) * 8
                        let half = min(3, Int(spin))
                        let bit = (i + half) % 2 == 0
                        let phase = half < 3 ? frac(spin) : ease(3, 5.12, spin)
                        flap(bit ? "0" : "1", half == 3 ? " " : bit ? "1" : "0", phase, .lilac)
                    }
                }
            }

            for x in [-901.0, 901] {
                for y in [-408.0, 387] { bolt(pt(x, y), 16, .sky, 0.38 * x) }
            }
        }
    }

    func wonder(_ t: Double) {
        let f = t - Interlude.wonder
        let b = PrintBeat(t)
        let go = ease(0.54, 1.88, f)
        let shake = sin(2.91 * f)
        let pos = pt(1229 + 36 * shake + 121 * go, 493 - 35 * go)
        let sun = pt(813 + 91 * shake, 630 - 129 * go)

        gradient(.dusk, .navy, pt(0, 140), pt(122, 892))
        moon(sun, 518 + 17 * b.kick, .red, shadow: .wine)
        powerLines(f * 314, 94, 0.71, .coal.alpha(0.85))
        blocks(f * 637, 1373, 1.11, .coal, .lilac, seed: 214)
        var p = Pose(t)
        p.nod = 0.91 - 1.58 * go
        p.turn = -0.28 + 0.13 * go
        p.yaw = -0.325 - 0.307 * ease(0.49, 1.68, f)
        p.lookDown = 11.7 - 18.4 * ease(0.68, 1.41, f)
        p.gaze = -1.97 - 4.18 * ease(0.36, 0.68, f)
        p.reflection = 0.69 + 0.29 * b.voice
        p.air = 0.77 + 0.91 * go
        p.tension = 0.17 + 0.69 * go
        p.worry = 0.24 + 0.6 * go
        p.glow = 0.44
        p.lid = 0.67 + 0.33 * go
        p.lip = 0.119 + 0.48 * bell(0.46, 1.08, 1.52, 2.29, f)
        p.tilt = -0.143 + 0.096 * go
        p.blink(108.556)
        illuminated(0.095, 0.157, 2716 - 2234 * f) {
            camera(pt(0, 351), pos, 1.83 + 0.67 * go + 0.031 * Score.swell(t), 0.021) { drawPortrait(p) }
        }

        // Let the wrist lead. The fingers are still opening when she blinks.
        let scale = 9.33
        let reach = bell(0, 0.457, 0.523, 0.99, f)
        let wrist = pt(1175 + 251 * go - 48 * reach, 969 + 635 * go - 59 * reach)
        let angle = 0.259 + 0.048 * reach - 0.174 * go
        let palm = Palm(0.45 - 0.34 * bell(0.049, 0.51, 0.579, 1.08, f) + 0.235 * go)

        place(wrist, angle, scale) { openPalm(palm, sleeve: true) }

        // At her blink it slips away. Only the last encounter ends in a landing.
        let tip = wrist + palm.ringTip.rotated(angle) * scale
        let flutter = pt(22 * sin(f * 5.13), -16 * cos(f * 7.86))
        let hover = tip + pt(78, -209 + 22 * reach)
        let flight = pt(638 - 434 * go, 245 - 122 * go)
        let moth = hover.to(flight, ease(0.49, 0.93, f)) + flutter

        place(moth, -0.131 - 0.33 * go + 0.16 * shake, 0.33 - 0.075 * go) {
            atlas(t, 1, 0.57 + 0.81 * sin(f * 15), 0.18, 1)
        }
        scraps(f - 0.49, origin: moth, heading: -1, count: 32, scale: 0.57)
        streaks(t, 75, 1684, .ivory.alpha(0.33), drop: 0.24)
    }
}
