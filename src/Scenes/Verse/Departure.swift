import Darwin

extension Canvas {
    func openEye(_ t: Double) {
        let tick = Score.swell(t, phase: 0.297)
        var p = Pose(t)
        p.lid = ease(0.034, 0.24, t) * (1 - ease(0.435, 0.554, t))
        p.gaze = 3 - 3.9 * ease(0.126, 0.271, t)
        p.reflectedTrain = 1.81 - t * 4.3
        let k = 1.0 + 0.031 * tick
        rect(0, 0, 1920, 1080, .coal)
        camera(profileEyeCenter, pt(978, 526), k * (48 - 18 * snap(0, 0.45, t)), -0.15 + 0.06 * t) {
            profileHead(p)
        }
        rect(0, 0, 1920, 1080, .coal.alpha(1 - ease(0.01, 0.18, t)))
    }

    func signalIntro(_ t: Double) {
        let tick = Score.pulse(t, phase: 0.047, interval: 0.25, fall: 22)
        let u = t - 0.55
        let open = snap(0.54, 1.06, t)
        let eased = ease(0.91, 2.91, t)
        let go = ease(3.32, 4.08, t)
        let level = 0.51 + 0.27 * open + 0.11 * tick - 0.63 * bell(1.45, 1.55, 1.8, 1.93, t)
        let pan = 201 * u + u * u * 77
        night(u, 102 + 29 * u, pt(1296 + 86 * u, 453), 330, dark: true)
        powerLines(pan, 167, 1.33, .coal)
        train(front: 2314 - 1921 * (t - 1.496), top: 437, scale: 0.93, cars: 6)
        rect(0, 891, 1920, 189, .navy)
        for i in 0..<16 {
            let x = Double(i) * 176 - wrap(pan * 2, 176)
            polygon([pt(x, 909), pt(x + 64, 909), pt(x - 23, 998), pt(x - 84, 998)], .dusk)
        }
        rect(0, 1030, 1920, 26, .coal)
        let center = pt(965 - 443 * eased - 1318 * go, 532 + 131 * eased - 75 * go)
        let zoom = 6.8 - 3.51 * open - 2.53 * eased + 0.04 * tick
        place(center, 0.16 * (1 - open) - 0.088 * eased, zoom) { crossing(level) }
        streaks(u, 78, 1236, .periwinkle.alpha(0.37), drop: 0.39)
        if t > 3.49 {
            train(front: 2269 - 7713 * (t - 3.54), top: 18, scale: 3.24, dark: true)
        }
    }

    func platform(_ t: Double) {
        let f = t - Score.platform
        let rise = snap(0, 0.74, f)
        let breath = cos(t * 2.9) * 4
        let kick = Score.pulse(t, phase: 0.051, fall: 15)
        let sway = f * 36 + 72 * rise
        let sky = pt(1494 - 12 * f, 396)

        gradient(.coal, .lake, pt(0, 0), pt(0, 969))
        moon(sky, 349, .red, shadow: .wine)
        blocks(sway * 0.3, 795, 0.68, .dusk, .lilac, seed: 277)
        blocks(sway * 0.6, 1059, 1.02, .navy, .periwinkle, seed: 163)
        rect(0, 712, 1920, 337, .navy.alpha(0.76))
        mast(85 - sway * 0.8, 198, 763, .coal)
        mast(1917 - sway * 0.8, 146, 834, .coal)
        path(.coal, 4, -268, 89) { quadTo(856, 258, 2189, 60) }
        path(.coal, 6, -40, 35) { quadTo(997, 105, 2126, 108) }
        path(.navy, 2.6, -29, 77) { quadTo(1142, 249, 2096, 125) }
        path(.coal, 2, 1143, 122) { lineTo(1143, 143) }
        for i in 0...18 {
            let x = Double(i) * 132 - wrap(sway, 132)
            rect(x, 722, 7, 219, .lake)
            rect(x + 7, 723, 5, 219, .coal)
        }
        rect(0, 715, 1920, 11, .coal)
        rect(0, 744, 1920, 3, .lake)

        // The train name is painted across the skyline. The far layers
        // move first, the letters are the last pieces to come to rest.
        let letters = box(157 - 8 * f, 211 + breath, 967 + 12 * f, 350 + 8 * kick)
        pieces("UNSENT", .headline, letters, .ivory, 0.002) { i, _ in
            let n = Double(i)
            let on = snap(0.047 * n, 0.41 + 0.047 * n, f)
            let off = ease(3.12 + 0.054 * n, 3.8 + 0.054 * n, f)
            return (
                pt((1 - on) * 161 - 418 * off, 199 * (1 - on) - n * 32 * off), -0.09 * (1 - on),
                0.93 + 0.07 * on, on * (1 - off)
            )
        }

        let u = bell(4.76, 5.14, 7.13, 7.54, t)
        if u > 0 {
            mask(box(151 - 7 * f, 584, 770 * u, 68)) {
                title("SLEEPWALKER", .label, box(153 - 7 * f, 590 + breath, 388, 48), .red, 0.164)
                line(pt(562 - 7 * f, 615 + breath), pt(799 - 7 * f, 615 + breath), 3, .red)
            }
        }
        train(front: 2175 - 1721 * (f - 0.31), top: 710 - 38 * rise, scale: 0.42)
        rect(0, 880, 1920, 200, .coal)
        rect(0, 885, 1920, 15, .red)
        rect(0, 921, 1920, 4, .frost)
        for i in -4...17 {
            let v = Double(i) * 155 - wrap(sway * 1.2, 155)
            let x = v + 0.45 * (v - 1070)
            polygon([pt(v, 930), pt(v + 28, 930), pt(x + 40, 1080), pt(x, 1080)], .navy)
        }
        let size = 0.603 + 0.025 * rise
        let x = 1308 + 110 * (1 - rise) - 21 * f
        let y = 953 + breath * 0.3
        var p = Pose(t)
        p.air = 0.44 + 0.23 * rise
        p.drift = 0.18 + 0.077 * sin(2.9 * f)
        p.beatWings(f) { 0.11 + 0.18 * cos(2.7 * $0) }

        // She draws back before the bass lands. The fingers release last.
        let slip = ease(5.951, 6.191, t)
        p.extend(t) { time in
            let hesitate = bell(4.69, 5.11, 5.12, 5.56, time)
            return 0.47 - 0.095 * hesitate + 0.44 * ease(5.18, 6.16, time)
                - 0.244 * ease(6.25, 7.17, time) + 0.074 * ease(7.15, 7.94, time)
        }
        p.gesture = .post(slip - 0.26 * ease(6.48, 7.45, t))
        p.tilt = -0.052 - 0.091 * ease(4.67, 5.31, t) + 0.183 * ease(5.71, 6.971, t)
        p.gaze = -1.71 + 1.3 * ease(6.48, 7.46, t)
        p.glow = 0.52 - 0.25 * rise
        p.blink(5.57, 0.13)
        oval(x + 187, y + 1, 356, 20, .navy)
        illuminated(0.084, 0.12, 2662 - wrap(f * 1160, 3272)) {
            camera(pt(245, 1336), pt(x, y), size) {
                profileView(p)
            }
        }
        let index = p.wrist + pt(-11, 66).rotated(p.wristAngle)
        let contact = pt(x, y) + (p.shoulderSpace(index) - pt(245, 1336)) * size
        let release = ease(6.055, 6.41, t)
        let lift = ease(6.42, 7.63, t)
        let carry = ease(6.055, 7.81, t)
        let flutter = sin(9.6 * (t - 6.055)) * release
        let angle = -0.49 + 0.27 * p.reach + 0.143 * flutter + 0.41 * release - 0.54 * lift
        let scale = 0.145 + 0.043 * carry
        let held = contact - pt(250, -132).rotated(angle) * scale
        let drift = pt(-20 * release - 242 * carry, 74 * release - 214 * lift + 12 * flutter)
        let pos = held + drift

        place(pos, angle, scale) {
            rect(-306, -173, 612, 348, .navy)
            letter(0, .red, seal: .star)
        }
        let thumb = pt(x, y) + (p.shoulderSpace(p.wrist) - pt(245, 1336)) * size
        place(thumb, p.wristAngle + p.lean - .pi / 2, size) { sealingThumb(slip) }
        streaks(t, 93, 695, .silk.alpha(0.27), drop: 0.38)
        let trainX = 2080 - 9981 * (t - 7.59)
        if t >= 7.56 {
            train(front: trainX, top: -164, scale: 3.44, dark: true)
        }
    }

    func openEnvelope(_ t: Double) {
        let f = t - Score.letter
        let tilt = 0.16 * sin(3.2 * f)
        gradient(.coal, .navy, pt(0, 0), pt(0, 1080))

        // Negative of the elevated line, seen through the letter flap.
        for s in [-1.0, 1.0] {
            place(960, 510, s * 0.124) {
                let y = s * 339
                rect(-1100, y, 2200, 27, .dusk)
                for i in -6...6 {
                    let x = Double(i) * 201 - wrap(568 * f, 201)
                    rect(x, y - 64, 14, 154, .dusk)
                }
            }
        }
        streaks(t, 61, 2172, .lilac.alpha(0.38), drop: 0.113)
        for i in 0..<9 {
            let v = Double(i)
            let age = frac(v * 0.41 + f * 0.45)
            place(2030 - 2210 * age, 495 + 451 * sin(v * 12.3), tilt + v * 1.94, 0.112 + 0.34 * age) {
                letter(0, i == 1 ? .red : .lake)
            }
        }

        // Hold the ticket square to the pocket until its lower edge is
        // past the lip. Then let it turn towards the press as the letter falls.
        let open = ease(8.255, 8.845, t)
        let pull = ease(8.60, 9.31, t)
        let clear = ease(9.31, 9.945, t)
        let scale = 1.72 + 0.058 * Score.swell(t, phase: 0.052) + 0.10 * f
        let flip = tilt - 0.05
        let centre = pt(925 - 43 * pull, 519 - 113 * pull).to(pt(960, 526), clear)
        let depth = 322 * pull + 502 * clear
        let pos = centre + pt(0, depth * scale).rotated(flip)

        place(pos, flip, scale) {
            letter(open, .red, seal: .star) {
                place(0, -depth, (-0.068 - flip) * clear, mix(0.39, 1.235 / scale, clear)) {
                    ticket()
                }
            }
        }
        pass(t, 9.696, 0.24, 189)
    }
}
