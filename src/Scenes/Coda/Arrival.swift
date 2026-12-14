import CoreGraphics

extension Canvas {
    private func berth(_ t: Double, _ lean: Double) {
        let f = t - Coda.arrival
        let pane = box(-571, -421, 2829, 1817)
        let x = 261 + 157 * lean - 47 * f
        let m = pt(x, 387 + 28 * f)

        gradient(.navy, .lake, pt(1286, 30), pt(1322, 721))
        firmament(f, m, 0.03 * f, 0.003, 0.72)
        moon(m, 196 + 39 * lean, .pearl, shadow: .lilac)
        blocks(117 * f, 968, 0.72, .dusk, .iris, seed: 607)
        blocks(197 * f, 1231, 0.96, .navy, .red, seed: 839)
        powerLines(433 * f, 844 - 21 * lean, 0.67, .coal, 2141)
        rect(-5, 942, 1933, 139, .coal)
        for i in 0...12 {
            let p = Double(i) * 177 - wrap(651 * f, 177)
            rect(p, 967, 149, 114, .navy)
        }
        glass(pane, 376 * f + 1633)
        condensation(f, 0.64)
        let rib = 916 + 116 * lean
        rect(rib - 64, -50, 118, 1251, .coal)
        rect(rib - 51, -50, 89, 1251, .navy)
        rect(rib - 36, -50, 6.1, 1251, .lake)
        rect(rib - 21, -50, 38.3, 1251, .dusk)
        for j in 0...3 {
            let y = 277.0 * Double(j) + 89
            bolt(pt(rib, y), 11, .sky)
        }
        rect(0, 0, 1920, 1080, .navy.alpha(0.253))
    }

    func arrival(_ t: Double) {
        let f = t - Coda.arrival
        let stop = ease(0.14, 2.041, f)
        let lift = ease(1.641, 3.442, f)
        let hush = ease(2.221, 3.411, f)
        let end = ease(3.25, 4.554, f)
        let fly = ease(3.917, 4.501, f)
        let fold = 0.04 * cos(f * 1.41)
        var p = Pose(t)
        p.extend(f) { age in
            let raise = ease(0.02, 1.89, age)
            let give = bell(2.09, 2.19, 2.22, 2.54, age)
            return 0.57 + 0.513 * raise + 0.107 * ease(1.64, 3.44, age)
                - 0.044 * ease(3.25, 4.55, age) - 0.006 * give
        }
        p.air = 0.21 + 0.13 * end
        p.glow = 0.21 + 0.52 * hush
        p.reflection = 0.68 + 0.23 * cos(f * 3.39)
        p.gaze = -3.25 + 0.53 * sin(f * 2.13) + 1.12 * fly
        p.tilt = -0.016 - 0.131 * stop + 0.087 * lift + fold
        p.lid = 0.98 - 0.32 * hush + 0.34 * fly
        p.smile = 0.45 * hush
        p.tension = 0.76 * (1 - hush)
        p.lip = 0.29 * bell(0.7, 1.77, 2.28, 2.87, f)
        p.beatWings(f) { -0.56 + 0.07 * cos(2.37 * $0) }
        p.blink(192.731)
        p.blink(195.332, 0.12)
        let z = 2.319 + 0.83 * stop + 0.37 * lift
        let head = pt(1298 + 199 * stop + 17 * sin(1.73 * f), 419 - 149 * stop + 119 * lift)

        // The pad gives first. The wrist follows, then she gathers the other fingers.
        let carry = bell(0.86, 1.9, 3.35, 4.19, f)
        let pressure = bell(2.041, 2.12, 2.15, 2.47, f)
        let curl = 0.67 - 0.57 * ease(0.91, 1.94, f) + 0.18 * ease(2.17, 3.28, f) + 0.19 * ease(3.38, 4.14, f)
        let hand = Palm(curl, carry: carry, pressure: pressure)
        p.gesture = .cradle(hand)

        func perch(_ u: Double) -> CGPoint {
            let point = p.wrist + hand.pad.at(u).rotated(p.palmAngle)
            return head + (p.shoulderSpace(point) - p.eye) * z
        }
        let tip = perch(0.43)
        berth(t, stop)
        let track = Canvas.mothHandoff

        // Leave space for the tapered abdomen as the camera closes in.
        let k = 0.827 - 0.18 * stop + 0.31 * lift
        let center = tip + pt(14, -62) * k
        let pos = cubic(track, pt(842, 91), pt(101, 284), center, stop)
        let free = 1 - stop
        let offset = pt(17 * sin(6.42 * f), 45 * (cos(5.71 * f + 1.7) - cos(1.7))) * free
        let open = ease(0.09, 1.53, f)
        let rest = bell(1.51, 2.22, 3.25, 3.92, f)
        let flap = 0.54 + 0.79 * sin(14.27 * (t - Coda.seat))
        let angle = mix(0.37 + 0.36 * sin(4.17 * f), 0.38, open) + 0.47 * end
        let wings = mix(flap, 1.04 + 0.14 * cos(4.43 * f), rest)
        let yaw = 0.21 * cos(3.7 * (t - Coda.seat)) * (1 - rest) + 0.258 * stop
        let pitch = 0.23 + 0.61 * open

        // Clear the hand before the first full downstroke brings the paper tail forward.
        let liftOff = pos + offset - pt(17 * end, 217 * ease(3.25, 4.16, f))
        let last = cubic(liftOff, pt(412, 199), pt(1006, 533), pt(978, 570), fly)
        let size = k + 1.33 * end + 5.18 * fly

        illuminated(0.24 - 0.128 * hush, 0.112, 3176 - wrap(681 * f, 4111)) {
            camera(p.eye, head, z) { profileView(p) }
        }

        // Extend the legs in the moth's space. At rest their tips coincide
        // with the hand. They lift with the thorax as soon as it takes off.
        let legs = bell(1.807, 2.041, 3.25, 3.51, f)
        if legs > 0 {
            let contact = bell(1.98, 2.041, 3.25, 3.36, f)
            oval(tip.x, tip.y + 3, 11 * k, 2.3, .plum.alpha(0.25 * contact))
            for side in [-1.0, 1.0] {
                let toe = perch(0.43 + side * 0.267)
                let foot = last + (toe - center) * legs
                let joint = last + pt(side * 4.9, 4.2).rotated(angle) * size
                let knee = joint.to(foot, 0.52) + pt(side * 9.7, -4.2) * (k * legs)
                let ankle = foot - pt(side * 4.3, 4.2) * (k * legs)
                path(.coal.alpha(legs), 1.68, joint) {
                    lineTo(knee)
                    lineTo(ankle)
                    lineTo(foot)
                }
            }
        }
        paperPass(
            t, from: last, angle: angle, size: size, beat: wings * (1 - fly),
            yaw: yaw * (1 - fly), pitch: mix(pitch, 0.27, fly))
    }

    // One crease on the left wing covers the change of viewpoint.
    // Sample the same sheet on both sides of the cut.
    private func paperPass(
        _ t: Double, from position: CGPoint = .zero, angle: Double = 0.85,
        size: Double = 39, beat: Double = 0, yaw: Double = 0, pitch: Double = 0.27
    ) {
        let dt = t - Coda.reply
        let fill = ease(-0.315, -0.025, dt)
        let u = fill * fill
        let press = pt(960, 540) - pt(-87, -31).rotated(0.85) * 39
        let departure = pt(-0.547, 0.87) * (22800 * pow(max(0, dt + 0.069), 1.49))
        let centre = position.to(press, u) + departure

        place(centre, angle, mix(size, 39, u)) {
            moth(beat, yaw, .red, pitch)
        }
    }

    func answer(_ t: Double) {
        let f = t - Coda.reply
        let u = ease(0.12, 1.367, f)
        let rest = ease(0.771, 2.36, f)
        let shift = Coda.easeIn(t)
        let x = 971 + 77 * sin(1.27 * f)
        let pole = pt(x, 457 + 61 * rest)

        gradient(.navy, .dusk, pt(19, 46), pt(681, 1079))
        moon(pole, 653 - 164 * rest, .red, shadow: .wine)
        firmament(f, pole, 0.067 * f, 0.013, 0.98)
        blocks(132 * f, 1331, 1.06, .coal, .iris, seed: 271)
        var p = Pose(t)
        p.air = 0.271 + 0.39 * u
        p.gaze = -5.41 + 4.23 * snap(0.321, 1.26, f)
        p.turn = -0.15 + 0.19 * u
        p.yaw = -0.65 * (1 - ease(0.47, 1.43, f))
        p.nod = 0.47 * cos(2.12 * f) + 0.62 * ease(1.471, 2.56, f)
        p.reflection = 0.63 + 0.181 * sin(f * 3.77)
        p.tension = 0.22 * (1 - ease(0.49, 1.26, f))
        p.worry = 0.68 * (1 - ease(0.38, 1.23, f))
        p.lid = 0.91 + 0.08 * u - 0.25 * rest
        p.lip = 0.215 * (1 - ease(0.54, 1.18, f))
        p.smile = 1.06 * rest
        p.glow = 0.41
        p.tilt = -0.031 + 0.106 * u - 0.198 * ease(1.08, 2.44, f)
        p.blink(197.29)
        p.blink(198.521, 1.479)
        let focus = pt(x - 27, 534 + 16 * sin(3 * f))
        let scale = 3.54 - 1.727 * snap(0.02, 2.617, f)
        illuminated(0.136 - 0.072 * rest, 0.34, 3573 - 1361 * f) {
            camera(pt(0, 332 - 24 * u), focus, scale, -0.041) { drawPortrait(p) }
        }
        glass(box(0, 0, 1920, 1080), 258 * f + 2216)
        condensation(f, 0.38, clear: focus + pt(0, 82))
        for i in 0...23 {
            let id = i * 51
            let size = 2 + 9 * randomUnit(id + 1)
            let x = wrap(randomUnit(id) * 2205 + 177 * f, 2205) - 130
            let y = wrap(randomUnit(id + 3) * 1251 - 241 * f, 1251) - 94
            let alpha = 0.76 * rest * (0.51 + 0.4 * cos(f * 3.3 + Double(i)))
            star(pt(x, y), size, .ice.alpha(alpha), 2.16 * f)
        }

        if f < 0.47 { paperPass(t) }
        if shift > 0 {
            train(front: Coda.lead(t), top: Coda.roof(t), scale: Coda.close, cars: Coda.cars, dark: true)
        }
    }
}
