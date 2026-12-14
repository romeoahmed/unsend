import CoreGraphics

extension Canvas {
    // Ice grows from the cold metal edge. Daughter branches start only
    // after the parent reaches their junction.
    private func ice(_ base: CGPoint, _ a: Double, _ length: Double, _ life: Double, _ rank: Int, _ ink: Ink)
    {
        if life < 0.003 || length < 4 { return }
        let tip = base + dir(a) * (length * min(1, life))
        let side = dir(a + tau / 4) * (length * 0.019)
        polygon([base + side, tip, base - side], ink)
        if rank < 1 { return }
        for k in 1...3 {
            let u = 0.21 * Double(k)
            let j = base + dir(a) * (u * length)
            let l = length * (0.54 - 0.3 * u)
            if life <= u { return }
            for sign in [-1.0, 1.0] {
                ice(j, a + sign * tau / 6, l, (life - u) * 2.1, rank - 1, ink)
            }
        }
    }

    func frost(_ r: CGRect, _ time: Double, _ density: Int = 19) {
        for i in 0..<density {
            let n = Double(i) / Double(density - 1)
            let x = r.minX + r.width * n
            let lower = i % 2 == 0
            let start = pt(x, lower ? r.maxY : r.minY)
            let angle = (lower ? -1 : 1) * Double.pi / 2 + (randomUnit(i * 31) - 0.5) * 1.6
            let size = r.height * (0.13 + 0.35 * randomUnit(4 + i))
            let age = time - 1.04 * randomUnit(561 + i)
            ice(start, angle, size, age * 1.1, 2, .pearl.alpha(0.36))
        }
    }

    private func carriageDoors(_ t: Double, _ freeze: Double, _ gap: Double) {
        let f = t - Score.freeze[0]
        let move = 139 * cos(f * 1.36)
        let fog = 0.16 + 0.54 * freeze
        let angle = 0.016 * sin(1.6 * t)

        for side in [-1.0, 1.0] {
            let inner = 960 + gap * side
            let a = inner + (side < 0 ? -1098 : 0)
            let r = box(a + 66, 72, 966, 815)
            rect(a, -189, 1098, 1548, .dusk)
            rect(a + 22, -189, 1054, 1548, .lake)
            rect(a + 22, 922, 1054, 8, .sky)
            rect(a + 22, 951, 1054, 71, .coal)
            rect(a + 22, 952, 1054, 21, .red)
            rect(a + 22, 1044, 1054, 350, .dusk)
            rect(inner + (side < 0 ? -21 : 0), -181, 21, 1483, .coal)
            rect(inner + (side < 0 ? -25 : 21), -181, 5, 1483, .lilac)
            rounded(r.insetBy(dx: -25, dy: -25).offsetBy(dx: 0, dy: 4), 75, .sky)
            rounded(r.insetBy(dx: -20, dy: -20), 72, .coal)
            roundMask(r, 58) {
                rect(r.minX, r.minY, r.width, r.height, side < 0 ? .violet : .lake)
                gradient(.dusk, .lilac, pt(0, 147), pt(0, 798))
                moon(pt(963 + 197 * side + move * 0.28, 478), 362, side < 0 ? .red : .sky)
                blocks(f * 340 + 399, 996, 0.887, .dusk, .iris, seed: 281)
                rect(r.minX, 723, r.width, 172, .coal)
                for i in 0..<6 {
                    let x = Double(i) * 177 + r.minX
                    rect(x, 745, 154, 173, .navy)
                    rect(x, 745, 154, 9, .sky)
                }
                let close = ease(21.43, 23.71, t)
                var pose = Pose(t)
                pose.touchWindow()
                pose.air = 0.41 - 0.32 * freeze
                pose.tilt = 0.072 * freeze - 0.119 * ease(22.38, 23.14, t)
                pose.gaze = -3.4 * ease(20.71, 21.42, t) + 1.8 * ease(23.12, 23.42, t)
                pose.lookDown = 10 * bell(21.16, 21.89, 22.45, 23.1, t)
                pose.blink(22.35, 0.069)
                pose.sing(0.85)
                pose.drift = 0.08
                pose.glow = 0.25
                let scale = 1.13 + close * 0.33

                // Keep the fingertip fixed to the glass as the camera moves.
                let touch = ease(21.89, 22.402, t)
                let tip = ((pose.fingertip - pt(269, 0)) * scale).rotated(-angle)
                let x = inner + side * mix(418 - 133 * close, 157 - tip.x, touch)
                let y = mix(126 + 22 * freeze + 35 * close, 438 - tip.y, touch)

                if side < 0 {
                    place(x, y, angle, scale) {
                        mirror()
                        place(-269, 0) {
                            profileView(pose)
                            let age = t - 22.41
                            if age > 0 {
                                let at = pose.fingertip
                                for j in 0..<6 {
                                    let a = Double(j) * tau / 6 - 0.39
                                    ice(at, a, 30 + 23 * randomUnit(j + 491), age * 1.4, 2, .ice.alpha(0.54))
                                }
                                ring(
                                    at.x, at.y, 7 + 43 * ease(0, 0.613, age), 1.1,
                                    .ice.alpha(1 - ease(0.07, 0.63, age)))
                                disc(at, 4.1, .ice)
                            }
                        }
                    }
                } else {
                    // Her reflection goes missing just before the doors close.
                    scope {
                        context.setAlpha((0.32 + fog * 0.48) * (1 - ease(22.43, 23.48, t)))
                        context.beginTransparencyLayer(in: r, auxiliaryInfo: nil)
                        place(x, y, -angle, scale) { place(-269, 0) { profileView(pose) } }
                        context.endTransparencyLayer()
                    }
                }
                rect(r.minX, r.minY, r.width, r.height, .violet.alpha(fog * 0.25))
                rect(r.minX, r.minY, r.width, r.height, .coal.alpha(0.29 * (1 - ease(21.38, 21.75, t))))
                glass(r, 589 * f + side * 611)
                frost(r, min(1.91, f * 1.6), 19)
            }
            for k in 0..<6 {
                let u = Double(k)
                let x = inner + side * (61 + u * 186)
                disc(x, 917, 8, .coal)
                disc(x + 1, 915, 5, .sky)
            }
        }
    }

    func freeze(_ t: Double) {
        let cue = Score.freeze
        let f = t - cue[0]
        let u = ease(-0.036, 0.323, f)
        let k = Score.pulse(t)
        let going = ease(21.23, 21.73, t)
        let close = ease(21.47, 23.86, t)
        let whip = ease(23.77, 24.05, t)
        let gap = 174 * (1 - u) + 114 * bell(21.52, 22.48, 23.415, 23.93, t)

        rect(0, 0, 1920, 1080, .coal)
        let middle = pt(960 - 204 * close + 250 * whip, 504 + 43 * close)
        place(1920, 0) {
            mirror()
            camera(
                middle, pt(960 + 515 * whip, 538), 1.04 + 0.24 * (1 - u) + 0.054 * f + 0.44 * close,
                0.023 - 0.035 * close
            ) {
                rect(673, 0, 589, 1080, .lilac)
                hatch(box(660, -180, 620, 1420), 25, 5, .pearl, -0.18, t * 76)
                carriageDoors(t, u, gap)
            }
        }

        if going < 1 {
            let enlarge = 1 + 0.02 * k
            place(960, 551, -0.076 + 0.01 * f, enlarge) {
                pieces("FREEZE", .headline, box(-833, -208, 1666, 391), .ivory, 0.014) { i, _ in
                    let rise = snap(0.021 * Double(i), 0.24 + 0.021 * Double(i), f)
                    let j = Double(i) - 2.5
                    return (
                        pt(going * j * 122, (1 - rise) * 314 + going * (j < 0 ? -894 : 831)),
                        0.11 * j * going, 1, rise * (1 - going)
                    )
                }
                if t > cue[1] {
                    let pop = Score.hit(t, cue[1], 16)
                    place(560, 269 + 733 * going, 0.19, 1 + 0.16 * pop) {
                        rect(-174, -100, 348, 200, .red)
                        word("UP", .headline, box(-103, -72, 206, 144), .ivory, t - cue[1], 0.08)
                    }
                }
            }
        }

        if t > cue[2] {
            let center = 378 - 35 * close
            let fade = 1 - ease(23.79, 24.02, t)
            place(center - 784 * whip, 199, -0.035, 0.93 + 0.078 * close) {
                let w = snap(cue[2], cue[2] + 0.081, t)
                let top = (372 + 321 * snap(cue[3] - 0.041, cue[3] + 0.067, t)) * w
                mask(box(-215, -74, top, 208)) {
                    rect(-215, -74, top, 208, .coal)
                    word("when", .voice, box(-179, -37, 306, 117), .ivory, t - cue[2])
                    word("I’m", .voice, box(173, -40, 248, 120), .ivory, t - cue[3])
                }
                let open = snap(cue[4] - 0.046, cue[4] + 0.080, t)
                mask(box(-215, 134, 694 * open, 322)) {
                    rect(-215, 134, 694, 322, .ivory)
                    word("NEAR", .headline, box(-192, 161, 645, 265), .coal, t - cue[4], 0.16, -0.003)
                }
                let reveal = snap(cue[5], cue[5] + 0.122, t)
                if reveal > 0 {
                    mask(box(-142, 450, 614, 277 * reveal)) {
                        rect(-142, 450, 614, 277, .coal)
                        title("you", .voice, box(-109, 466, 542, 237), .red.alpha(fade))
                    }
                }
            }
        }
    }
}

extension Pose {
    mutating func touchWindow() {
        extend(time) { t in
            0.08 + 0.92 * bell(20.71, 22.24, 24.31, 25.86, t)
        }
        let curve = 0.42 * (1 - ease(21.3, 22.41, time)) + ease(23.94, 24.795, time)
        gesture = .pane(curve)
    }
}
