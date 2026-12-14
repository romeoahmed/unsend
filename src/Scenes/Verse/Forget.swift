import CoreGraphics

enum ForgetView { case platform, cabin, closeUp }

extension Canvas {
    func forget(_ t: Double, _ view: ForgetView) {
        let cabin = view == .cabin
        let cue = Score.forget
        let f = t - cue[0]
        let kick = Score.pulse(t)
        let inhale = bell(27.7, 28.45, 29.65, 31.34, t)
        let dolly = ease(30.63, 31.645, t)
        let impulse = Score.hit(t, cue[0], 6) + Score.hit(t, cue[3], 6) + Score.hit(t, cue[6], 6)
        let hand = 1 - ease(24.64, 25.97, t)
        let focus = pt(
            1231 + 190 * hand - 13 * f - 31 * inhale + 8 * sin(f * 5.4),
            627 - 111 * hand + 12 * cos(f * 3.1) - 79 * inhale)
        let centre = cabin ? pt(1469 - 11 * (f - 2), 464 + 19 * cos(f * 3.2)) : focus.to(pt(960, 524), dolly)
        let scale =
            cabin
            ? (1.84 + 0.09 * impulse + 0.108 * (f - 2))
            : (2.78 + 1.21 * inhale + 0.044 * f + 0.13 * impulse) * pow(9.1, dolly)
        let angle =
            cabin ? 0.051 - 0.056 * (f - 2) : (0.032 - 0.004 * f - 0.068 * inhale + 0.012 * cos(f * 2.2))
        let x = 945 + 40 * (f - 2.05)
        if cabin {
            rect(0, 0, 1920, 1080, .navy)
            place(x, 118, 0.067) {
                mirror()
                rect(-114, -238, 1580, 1272, .red)
                rect(-116, -226, 1530, 49, .wine)
                rect(-63, -26, 1468, 957, .ivory)
                rect(-63, 940, 1480, 9, .ivory)
                hatch(box(-111, -22, 34, 954), 14, 5, .wine)
                for i in 0..<23 { disc(-64, Double(i) * 42 - 5, 8, .red) }
                for i in 0..<4 {
                    let u = Double(i) * 458 - 95
                    rounded(box(u, -84, 216, 45), 20, .coal)
                    rounded(box(u, 957, 216, 45), 20, .coal)
                }
                rect(5, 35, 7, 831, .coal)
                rect(19, 35, 3, 831, .coal)
            }
        } else {
            night(f, 482, pt(1442 + 28 * f, 471), 581, dark: true)
            gradient(.coal.alpha(0), .coal.alpha(0.82), pt(840, 362), pt(684, 947))
            streaks(f, 53, 1440, .lilac.alpha(0.39), drop: 0.05)
        }
        var p = Pose(t)
        p.gaze =
            (-0.78 + 1.26 * ease(24.87, 25.12, t) - 1.74 * ease(26.68, 26.83, t) + 1.5 * ease(27.78, 28.05, t))
            * (1 - dolly)
        p.tilt = (-0.039 + 0.054 * sin(2.4 * f) - 0.069 * inhale) * (1 - dolly)
        if view == .platform {
            p.touchWindow()
            p.lookDown = 9 * bell(23.84, 24.31, 24.91, 25.64, t)
            p.tilt -= 0.126 * bell(24.15, 24.86, 25.27, 25.96, t)
        }
        if cabin {
            p.yaw = -0.565 + 0.323 * ease(26.22, 27.77, t)
            p.turn = -0.12 + 0.23 * ease(26.63, 27.87, t)
            p.tilt = -0.162 + 0.094 * ease(26.36, 27.74, t)
            p.nod = 0.64 * cos((t - 26.2) * 2.25)
            p.worry = 0.42 + 0.45 * ease(26.51, 27.74, t)
            p.gaze = -4.2 + 3.47 * ease(26.77, 26.95, t)
            p.blink(27.42, 0.048)
        }

        let listen = bell(29.733, 29.875, 30.59, 31.324, t)
        p.gaze -= 3.6 * listen
        p.lookDown -= 5.1 * listen
        p.tilt += 0.139 * bell(29.94, 30.432, 30.594, 31.25, t)
        p.sing(1)
        p.tension = cabin ? 0.71 : 0.17 + 0.13 * kick
        p.air = 0.78 + 0.54 * inhale + 0.051 * kick
        p.beatWings(f) { 0.26 * sin($0 * 2.8) - 0.1 }
        p.glow = 0.15 + 0.14 * kick + 0.35 * inhale
        p.reflection = 0.58 * inhale + 0.45 * dolly
        p.blink(24.73, 0.126)
        p.blink(25.942, 0.045)
        p.blink(28.49)
        let beam = 2661 - wrap(f * 1318, 2538)
        let shade = (cabin ? 0.117 : 0.089 + 0.038 * cos(f * 2.1)) * (1 - dolly)
        illuminated(shade, 0.085 * (1 - dolly), dolly > 0.06 ? nil : beam) {
            if cabin {
                // A glance into the carriage interrupts the profile. The
                // ticket edge stays on top of the hair throughout the pan.
                scope {
                    let edge = x + 114 / cos(0.067)
                    context.addLines(between: [
                        pt(edge + 118 * tan(0.067), 0), pt(2020, 0), pt(2020, 1080),
                        pt(edge - 962 * tan(0.067), 1080),
                    ])
                    context.closePath()
                    context.clip()
                    camera(pt(-29, 331), centre, scale, angle) { drawPortrait(p) }
                }
            } else {
                camera(p.eye, centre, scale, angle) { profileView(p, full: false) }
            }
        }

        if dolly < 0.91 { reflections(f + 0.27, 746, 0.25 * (1 - dolly)) }
        if dolly < 0.88 {
            let mouth =
                cabin
                ? centre + (Portrait(p).projectedMouth(p) - pt(-29, 331)).rotated(angle) * scale
                : centre + (p.lips - p.eye).rotated(angle) * scale
            scraps(t - 24.81, origin: mouth, heading: -1, count: 12, scale: 0.77)
            scraps(t - 26.745, origin: mouth, heading: -1, count: 8, scale: 0.68)
            scraps(t - cue[9] - 0.032, origin: mouth, heading: -1, count: 31, scale: 1.02)
        }

        if view == .platform {
            let end = ease(cue[2], 26.02, t)
            let clear = 1 - ease(25.48, 25.668, t)
            let size = 26 * impulse + 7 * kick
            let r = box(105 - 11 * f, 277 - size / 2 - 127 * end, 745 + 42 * f + size, 376 + size - 131 * end)
            pieces("FORGET", .headline, r, .ivory, -0.002) { i, _ in
                let j = Double(i)
                let enter = snap(0.033 * j, 0.36 + 0.033 * j, f)
                let exit = ease(25.25 + j * 0.032, 25.74 + j * 0.032, t)
                return (
                    pt((1 - enter) * 82 - exit * (138 + (6 - j) * 73), (1 - enter) * 167 - 122 * exit),
                    -0.19 * (1 - enter) - 0.057 * (6 - j) * exit, 0.84 + 0.16 * enter, enter * clear
                )
            }
            word("the", .voice, box(126, 130, 258, 144), .ivory, t - cue[2], 0.128)
        } else if cabin {
            let out = ease(27.89, 28.24, t)
            place(99 + 24 * (f - 2), 30 - 735 * out, 0.067) {
                title("the", .voice, box(8, 106, 215, 121), .red)
                let size = Score.hit(t, cue[3], 7)
                word(
                    "WORDS", .headline, box(1 - 16 * size, 266 - 14 * size, 764 + 32 * size, 301 + 28 * size),
                    .coal, t - cue[3], 0.129, -0.012)
                word("that", .voice, box(241, 616, 328, 149), .coal, t - cue[4])
                word("I", .voice, box(616, 615, 123, 148), .red, t - cue[5])
            }
        } else {
            let small = ease(28.60, 28.884, t)
            let exit = ease(cue[9] + 0.13, 30.81, t)
            place(0, -692 * exit) {
                word(
                    "NEED", .headline, box(118, 205 - 80 * small, 740 - 292 * small, 327 - 155 * small),
                    .ivory, t - cue[6], 0.139, -0.008)
                word("you", .voice, box(133, 319, 621, 314), .red, t - cue[7], 0.128)
                word("to", .voice, box(711, 557, 145, 94), .lilac, t - cue[8])
            }
            let age = t - cue[9]
            let r = box(112, 684 - 333 * exit, 752, 230 + 74 * exit)
            pieces("HEAR", .headline, r, .ivory, 0) { i, _ in
                let j = Double(i)
                let on = snap(j * 0.021, 0.15 + j * 0.021, age)
                let off = ease(30.79 + 0.044 * j, 31.12 + 0.068 * j, t)
                return (
                    pt(-off * (576 + 163 * (3 - j)), (1 - on) * 149 + off * (j - 1.0) * 61), -0.27 * off,
                    0.85 + 0.15 * on, on * (1 - off)
                )
            }
        }
        streaks(f, 34, 2980, .pearl.alpha(0.41), drop: 0.034)
    }
}
