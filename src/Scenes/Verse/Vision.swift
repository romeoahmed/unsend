import CoreGraphics

extension Canvas {
    func throughEye(_ t: Double) {
        let cue = Score.colour
        let u = ramp(cue[0], cue[1], t)
        let scale = 26.1 + 56 * pow(u, 2.4)
        let centre = pt(960, 524 + 16 * u)
        var pose = Pose(t)
        pose.reflection = 0.45
        pose.air = 0.8
        pose.tension = 0.17
        rect(0, 0, 1920, 1080, .navy)
        camera(pose.eye, centre, scale, -0.25 * u) { profileView(pose, full: false) }
        let z = snap(0, 0.34, u)
        place(960, 534, -0.016 - 0.085 * u, 0.69 + 0.45 * u) {
            mask(box(-317 * z, -133, 634 * z, 266)) {
                rect(-317, -133, 634, 266, .coal)
                title("These", .voice, box(-266, -104, 532, 203), .ivory)
            }
        }
    }

    func printShapes(_ t: Double) {
        let accent = Score.pulse(t)
        let cue = Score.colour
        let u = t - cue[1]
        let and = snap(cue[2], cue[2] + 0.27, t)
        let colour = snap(cue[3], cue[3] + 0.28, t)
        let pan = 52 * sin(2.4 * u)
        let angle = -0.13 + u * 0.085 + 0.04 * accent
        let beat = (t - Score.down) / Score.beat
        let cut = Int(beat)
        let turn = mix(Double((cut + 2) % 3), Double(cut % 3), snap(0, 0.16, frac(beat)))
        let cobalt = Ink.blue.to(.navy, 0.23 + 0.33 * ease(33.77, 34.52, t))
        let sky = Ink.coal.to(cobalt, colour)
        let red = Ink.red.to(.scarlet, colour * 0.6)
        let r = (453 + 32 * accent + 74 * cos(u * 1.9)) * (1 + ease(34.41, 34.77, t))

        rect(0, 0, 1920, 1080, sky)
        camera(.zero, pt(960 + pan, 530), 1, angle) {
            // A circle, a square, a triangle. Every block shares the same
            // registration cross, even when their print colours diverge.
            let spin = 0.56 * u + 0.22 * snap(0.55, 0.92, u) + 0.27 * and + 0.4 * colour
            place(0, 0, spin) {
                for i in 0..<3 {
                    let k = Double(i)
                    let f = snap(k * 0.14, k * 0.14 + 0.36, u)
                    let v = r * (1.21 + k * 0.20 + 2 * (1 - f))
                    frameLine(box(-v, -v, 2 * v, 2 * v), i == 0 ? 44 : 6, .ivory)
                }
                let dy = 193 * sin(3 * u)
                hatch(box(-935, -400 + dy, 487, 837), 22, 6, .ivory, 0, u * 213)
                hatch(box(590, -500 - dy, 469, 884), 39, 13, red, -1, u * 141)
            }

            for i in 0..<14 {
                let a = Double(i) * tau / 14.0 - 0.27 * u
                let p = dir(a) * (r + 54 + Double(i % 4) * 133)
                place(p, a) {
                    if i % 3 == 0 {
                        disc(0, 0, 25, .ivory)
                        ring(0, 0, 45, 4, .ivory)
                    } else {
                        rect(0, -5, 476, 10, i % 2 == 0 ? .ivory : red)
                    }
                }
            }
            disc(0, 0, r, red)
            circleMask(0, 0, r) {
                let s = r * 0.86
                place(0, 0, -spin * 1.68, 1.03 + 0.16 * accent) {
                    polygon([pt(0, -1.19 * s), pt(-1.04 * s, 0.71 * s), pt(1.04 * s, 0.71 * s)], .ivory)
                    rect(-s * 0.48, -s * 0.48, 0.96 * s, 0.96 * s, sky)
                    disc(0, 0, s * 0.37, .coal)
                    if u > 0.54 {
                        let v = s * snap(0.54, 0.92, u)
                        ring(0, 0, v * 0.82, 12, .coal)
                        frameLine(box(-v, -v, v * 2, v * 2), 27, .coal)
                    }
                }
            }
            ring(0, 0, r + 14, 5, .ivory)
            let x = -699 + 651 * colour
            place(x, 0, -0.028 + 0.017 * turn, 1 - 0.49 * and) {
                let w = 1400.0
                if colour < 0.95 {
                    rect(-55, -186, (w + 110) * snap(0, 0.22, u), 372, .coal)
                    word("SHAPES", .headline, box(0, -145, w, 291), .ivory, u, 0.18, 0.003)
                }
            }
            if t >= cue[2] && colour < 1 {
                place(470, 125 * (1 - colour), -0.26, 1 - colour * 0.6) {
                    disc(0, 0, 196 * and, .red)
                    word("and", .voice, box(-138, -75, 285, 126), .ivory, t - cue[2])
                }
            }
            if t >= cue[3] {
                let w = 1450.0
                rect(-780 * colour, -188, 1560 * colour, 376, .ivory)
                word("COLORS", .headline, box(-w / 2, -151, w, 302), .coal, t - cue[3], 0.175, -0.015)

                // A second ink on the trailing edge of the moving letterpress.
                let a = wrap((t - cue[3]) * 1890, 2200) - 1040
                mask(box(a, -177, 353, 368)) {
                    word("COLORS", .headline, box(-w / 2, -151, w, 302), .red, t - cue[3], 0.175, -0.015)
                }
            }
        }
    }

    // Projected copies fly outwards from the same vanishing point as the rails.
    func overwhelm(_ t: Double) {
        let q = t - Score.colour[4]
        let kick = Score.pulse(t)
        let z = pt(1171 + 260 * sin(q * 2.55), 452 - 182 * cos(q * 3.3))
        rect(0, 0, 1920, 1080, .coal)
        let roll = -0.17 + 0.16 * sin(q * 2.2) + 0.15 * kick
        let scale = 0.57 + 0.12 * kick
        camera(.zero, z, scale, roll) {
            for i in 0..<48 {
                let a = Double(i) * tau / 48 + q * 0.76
                let h = (i % 4 == 0 ? 0.081 : 0.029) + 0.015 * kick
                polygon(
                    [.zero, dir(a) * 4600, dir(a + h) * 4600], i % 3 == 0 ? .blue.to(.navy, 0.34) : .dusk)
            }
            for j in 0...6 {
                let u = (Double(j) + frac(q * 1.94)) / 7
                let v = pow(1.98, u * 7 - 3.3)
                place(0, 0, u * 1.29 - 0.78 + 0.16 * sin(q * 2.5), v) {
                    let colour: Ink = (j - Int(floor(q * 1.94))).isMultiple(of: 2) ? .red : .ivory
                    ring(0, 0, 461, 51, colour)
                    ring(0, 0, 424, 5, colour)
                    frameLine(box(-835, -443, 1670, 886), 11, colour)
                    for side in [-1.0, 1.0] {
                        place(0, 0, side < 0 ? Double.pi : 0) {
                            rect(-850, 386, 1700, 218, colour)
                            title("OVERWHELM", .headline, box(-828, 404, 1656, 182), .coal, -0.005)
                        }
                    }
                }
            }
        }
        let grow = snap(0, 0.28, q)
        place(966, 513, -0.079 + 0.085 * sin(2.5 * q), 0.85 + 0.13 * grow + 0.03 * kick) {
            rect(-924 * grow, -166, 1848 * grow, 332, .coal)
            word("OVERWHELM", .headline, box(-893, -133, 1786, 266), .ivory, q, 0.16, -0.005)
        }
    }

    func iris(_ t: Double) {
        let f = t - Score.colour[5]
        let start = Score.colour[6]
        let exit = ease(39.42, 40.034, t)
        let s = snap(start, start + 0.38, t)
        let open = (1 - exit) * (0.73 + 0.27 * s - 0.73 * bell(37.25, 37.41, 37.45, 37.60, t))
        let push = 1.18 - 0.38 * s + 0.126 * f + Score.pulse(t) * 0.025

        rect(0, 0, 1920, 1080, .coal)
        place(953, 543, -0.144 + 0.08 * s + f * 0.018, push) {
            let x = 221 - 262 * s + 38 * cos(f * 4)
            let h = 675 * open
            if h > 1 {
                scope {
                    context.move(to: pt(-1153, 52))
                    cubicTo(-621, -h * 1.06, 236, -h * 1.19, 1150, -60)
                    cubicTo(570, h * 0.88, -141, h, -1153, 52)
                    context.clip()
                    rect(-1300, -799, 2600, 1600, .ivory)
                    hatch(box(-1273, -703, 829, 1135), 16, 6, .sky, 0.63, 74 * t)
                    place(x, -28, -0.49 * f) {
                        disc(0, 0, 557, .coal)
                        disc(0, 0, 487, .red)
                        for i in 0..<48 {
                            let a = Double(i) * tau / 48
                            let r = 380 + randomUnit(i) * 99
                            line(dir(a) * 312, dir(a) * r, i % 6 == 0 ? 22 : 6, .wine)
                        }
                        ring(0, 0, 415, 5, .ivory)
                        disc(0, 0, 361, .coal)
                        ring(0, 0, 340, 2, .lake)
                    }
                    disc(x + 216, -236, 88, .ivory)
                    disc(x + 76, -180, 20, .ivory)
                    if t < 37.43 {
                        word("my", .voice, box(x - 213, -130, 432, 253), .ivory, f)
                    } else if t >= start {
                        let r = box(-782, -121, 1592, 251)
                        word("VISION", .headline, r, .coal, t - start, 0.174, 0.016)
                        circleMask(x, -28, 557) {
                            word("VISION", .headline, r, .ivory, t - start, 0.174, 0.016)
                        }
                    }
                }
            }
            path(.red, 12, -1153, 57) { cubicTo(-401, 1.12 * h + 124, 547, h * 1.13 + 94, 1172, -62) }
            for i in 0..<11 {
                let p = Double(i) / 10
                let u = mix(-1152, 1150, p)
                let y = -0.80 * h * sin(p * Double.pi) - 76 * p + 22
                let l = 100 + 71 * cos(p * 4.51)

                polygon([pt(u, y), pt(u - 91, y + 6), pt(u - 201, y - l)], .coal)
                if i < 6 {
                    line(
                        pt(u, 109 + 0.79 * h * sin(p * Double.pi)),
                        pt(u - 138, 273 + 0.79 * h * sin(p * Double.pi)), 6, .red)
                }
            }
        }
        if exit > 0 { rect(0, 0, 1920, 1080, .coal.alpha(exit * exit)) }
    }
}
