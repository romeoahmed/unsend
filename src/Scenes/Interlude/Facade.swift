import Darwin

extension Canvas {
    // A window in the sorting office. The slats open in canon, then catch
    // the print on the far side of the glass. All coordinates are local.
    private func clerestory(
        _ id: Int, _ t: Double, _ f: Double, _ reveal: Double,
        _ hero: Bool, _ reflection: Bool, _ power: Double
    ) {
        let r = box(-184, -111, 368, 222)
        let ink: Ink = hero ? .red : (reflection ? .iris : (randomUnit(id + 18) < 0.22 ? .ivory : .sky))
        let on = hero ? 1.0 : sat(0.14 + 0.76 * randomUnit(id + 37) + 0.15 * power)
        let lamp = Ink.navy.to(ink, on)

        rect(-216, -142, 432, 290, .dusk)
        rect(-204, -127, 411, 256, .coal)
        mask(r) {
            rect(-184, -111, 368, 222, lamp)
            rect(-183, -100, 366, 26, .coal.alpha(0.24))
            rect(-142, -98, 273, 8, .ivory.alpha(0.65 * on))
            if hero {
                let textScale = 1 + 0.037 * power
                place(0, 0, 0, textScale) {
                    title("WORDS", .headline, box(-159, -54, 318, 108), .ivory, 0.009)
                }
            } else if reflection {
                var p = Pose(t)
                p.tilt = -0.09 + 0.07 * sin(t * 5.4)
                p.air = 0.64
                p.gaze = -4 + 6 * ease(0.6, 1.69, f)
                p.blink(81.14)
                p.turn = -0.51 + 1.14 * ease(0.37, 1.74, f)
                camera(pt(0, 354), pt(13 + 13 * cos(f * 4.03), 7), 0.68) { drawPortrait(p) }
                rect(-184, -111, 368, 222, .violet.alpha(0.25))
            } else {
                let u = randomUnit(id + 1)
                if u > 0.63 {
                    rect(-185, 23, 372, 88, .navy)
                    for k in -2...2 {
                        let x = Double(k) * 84
                        let h = 8 + 68 * randomUnit(id + k * 113)
                        rect(x - 28, 23 - h, 62, h, .dusk)
                        for s in 1..<Int(h / 7) + 1 {
                            rect(x - 23, 28 - 7 * Double(s), 39, 2, .lake)
                        }
                    }
                } else if u > 0.2 {
                    for x in [-107.0, 59] {
                        let h = 74 + 91 * randomUnit(id + Int(x))
                        rect(x - 56, 106 - h, 107, h, .dusk)
                        for j in 0..<Int(h / 27) {
                            let y = 112 - h + Double(j) * 27
                            rect(x - 52, y, 99, 22, .navy)
                            rect(x - 18, y + 7, 33, 6, .sky)
                        }
                    }
                } else {
                    let x = 56 * cos(2.57 * f + Double(id))
                    line(pt(x, 97), pt(x + 11, -21), 8, .dusk)
                    for j in 0..<10 {
                        let a = 0.74 * Double(j)
                        place(x + 8, 56 - Double(j) * 10, a) { oval(0, 31, 11, 34, .dusk) }
                    }
                    rect(x - 37, 63, 74, 62, .navy)
                }
                rect(-11, -115, 16, 235, .coal)
            }
            let spec = wrap(117 * t + Double(id), 810) - 330
            polygon(
                [pt(spec, -113), pt(spec + 46, -113), pt(spec - 65, 113), pt(spec - 111, 113)],
                .glint.alpha(0.12))
            let shutter = 216 * (1 - reveal)
            if shutter > 0.4 {
                rect(-185, -112, 370, shutter + 8, .navy)
                for j in 0..<Int(shutter / 17) {
                    rect(-185, -114 + shutter - Double(j) * 17, 370, 4, .dusk)
                }
                rect(-186, -114 + shutter, 372, 12, .coal)
            }
        }
        rect(-214, 120, 428, 18, .coal)
        rect(-213, 120, 427, 5, .lake)
        for x in [-191.0, 191] {
            rect(x - 2, -119, 4, 225, .lake)
        }
    }

    func facade(_ t: Double) {
        let f = t - Interlude.facade
        let beat = PrintBeat(t)
        let push = ease(1.39, 3.98, f)
        let nose = ease(0.05, 1.3, f)
        let pan = sin(f * 2.21)
        let anchor = pt(69 * pan - 592 * (1 - push), 289 * (1 - nose) - 91 * pan)
        let center = anchor.to(.zero, push)
        let scale = pow(2, (-0.52 + 0.44 * nose + 2.43 * push)) * (1 + 0.023 * Score.swell(t, phase: 0.526))
        let roll = (0.14 * pan - 0.19) * (1 - push) - push * 0.112

        rect(0, 0, 1920, 1080, .coal)
        camera(center, pt(960, 540), scale, roll) {
            for y in -4...5 {
                for x in -7...5 {
                    let u = 448.0 * Double(x)
                    let v = 315.0 * Double(y)
                    if abs(u - center.x) * scale > 1350 + 224 * scale
                        || abs(v - center.y) * scale > 1000 + 150 * scale
                    {
                        continue
                    }
                    let id = x * 83 + y * 371 + 41
                    let hero = x == 0 && y == 0
                    let reflection = x == -1 && y == 0
                    let at =
                        hero
                        ? 1.47 : (reflection ? 0.21 : 0.4 + 0.105 * Double(x + y) + randomUnit(id) * 0.51)
                    let reveal = snap(at, at + 0.52, f) * (1 - (reflection || hero ? 0 : ease(2.01, 2.84, f)))
                    place(u, v) { clerestory(id, t, f, reveal, hero, reflection, beat.voice) }
                }

                let k = 315.0 * Double(y)
                rect(-3680, k - 164, 6900, 21, .coal)
                rect(-3680, k - 158, 6900, 3, .lake)
            }
        }

        // Keep the cables slung below her window as the camera climbs.
        if f < 2.73 {
            let y = 1362 - 482 * snap(0.01, 1.47, f) - 115 * pan + 680 * ease(1.45, 2.73, f)
            for i in 0..<4 {
                let j = Double(i)
                path(.coal, i == 0 ? 14 : 5, -61, y - 64 + j * 41) {
                    quadTo(631, y + 503 + 51 * j, 1998, y - 76 - 94 * pan + j * 62)
                }
            }
        }

        let rest = ease(0.27, 1.64, f)
        let away = ease(1.39, 2.69, f)
        let x = 353 + 1171 * rest - 2171 * away
        let bank = bell(0.51, 0.89, 1.11, 1.42, f)
        let dive = bell(1.272, 1.684, 1.953, 2.427, f)
        let y = 187 + 252 * rest + 169 * cos(f * 6.42) - 177 * away - 201 * bank + 257 * dive

        place(x, y, 0.86 * pan - 1.2 * away, 0.47 + 0.63 * away) {
            moth(0.69 + 0.87 * sin(t * 22), 0.13, .scarlet)
        }
        rect(0, 0, 1920, 1080, .coal.alpha(1 - snap(-0.01, 0.42, f)))
        pass(t, 81.955, 0.43, 131, -57)
    }
}
