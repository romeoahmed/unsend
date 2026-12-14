import Darwin

extension Canvas {
    func compartment(_ t: Double) {
        let f = t - Interlude.compartment
        let b = PrintBeat(t)
        let lock = snap(0, 0.88, f)
        let closer = ease(0.71, 2.97, f)
        let off = ease(3.74, 3.99, f)
        let roll = 0.042 * sin(f * 3.58) * closer + 0.061 * off
        let ratio = pow(6.73, closer) * (1 + 0.014 * Score.swell(t))
        let aim = pt(mix(960, 1309, closer), 554)

        rect(0, 0, 1920, 1080, .coal)
        gradient(.navy, .lake, pt(960, 212), pt(960, 754))
        moon(pt(527 - 93 * f, 635), 392, .red, shadow: .coal)
        blocks(381 * f, 931, 0.77, .dusk, .frost, seed: 952)
        blocks(516 * f, 1270, 1.3, .navy, .iris, seed: 507)
        rect(0, 0, 1920, 1080, .coal.alpha(1 - lock))
        camera(aim, pt(960, 540), ratio, roll) {
            let sign = snap(0.23, 1.19, f)
            rect(-487, 847, 3046, 16, .red.alpha(sign))
            rect(-487, 874, 3046, 58, .coal.alpha(sign))
            for i in -3...12 {
                let x = 136 + 206 * Double(i)
                let delta = Double(i) * 0.035
                let slide = snap(delta, delta + 0.59, f)
                place(x, 554) {
                    rect(-104, -256 - 959 * (1 - slide), 208, 232, .sky)
                    rect(-104, 23 + 954 * (1 - slide), 208, 195, .lilac)
                    expose(ease(0.73, 0.98, slide)) {
                        rect(-104, -194, 208, 350, .coal)
                        rect(-104, 154, 208, 42, .red)
                        rect(-104, 164, 208, 6, .ivory)
                        rect(-104, 218, 208, 28, .navy)
                        rect(-104, 246, 208, 34, .coal)
                        rect(-104, 259, 208, 6, .dusk)
                        rect(-99, 277, 198, 18, .coal)
                        rect(-103, -233, 206, 4, .dusk)
                    }

                    let present = take.tokens.indices.contains(i)
                    let hero = i == 6
                    let token = present ? take.tokens[i].word : ""
                    let r = box(-91, -118, 182, 244)
                    let open = snap(delta, delta + 0.71, f)
                    let hot = hero ? 1 : 0
                    let radius = 36 + Double(hot) * 13
                    let radiusX = radius + (91 - radius) * open
                    let radiusY = radius + (122 - radius) * open
                    let shape = box(-radiusX, -radiusY, radiusX * 2, radiusY * 2)
                    rounded(shape.insetBy(dx: -8 * open, dy: -8 * open), 14, .navy)
                    roundMask(shape, radius - 27 * open) {
                        let tint: Ink = hero ? .red : (i % 2 == 0 ? .iris : .dusk)
                        rect(-93, -123, 186, 246, tint)
                        rect(-91, -114, 182, 7, .pearl)
                        rect(-91, -95, 182, 4, .coal.alpha(0.45))
                        rect(-91, 81, 182, 42, .navy)
                        rect(-91, 83, 182, 7, .sky)
                        if hero {
                            let watch = ease(1.98, 3.32, f)
                            moon(pt(-39 + 19 * watch, 3), 66, .wine, shadow: .plum)
                            var p = Pose(t)
                            p.air = 0.28 + 0.44 * watch
                            p.tilt = 0.14 - 0.291 * watch
                            p.gaze = -0.8 + 1.59 * ease(2.54, 2.74, f)
                            p.glow = 0.39 + 0.31 * b.voice
                            p.lip = 0.14 + 0.42 * watch
                            p.beatWings(f) { 0.44 + sin($0 * 4.9) * 0.18 }
                            p.extend(f) { 0.22 + 0.41 * ease(1.98, 3.32, $0) }
                            p.blink(98.42, 0.17)
                            let x = 3 - 21 * watch
                            camera(p.eye, pt(x, 0), 0.57 + 0.21 * watch, -0.03 * watch) {
                                profileView(p, full: false)
                            }
                        } else {
                            let dx = wrap(146 * f + Double(i) * 61, 271) - 123
                            line(pt(dx, -124), pt(dx - 150, 149), 39, .ivory.alpha(0.18))
                            for x in [-77.0, 77] {
                                rect(x - 1, -122, 2, 245, .coal.alpha(0.51))
                            }
                        }
                        if present {
                            let cover = 1 - ease(0.59, 1.84, f)
                            let c: Ink = i % 2 == 0 ? .coal : .ivory
                            let lamp: Ink = i % 2 == 0 ? .ivory : .coal
                            rect(-92, -122, 184, 244, lamp.alpha(cover))
                            star(.zero, 25 * (1 - open), .ivory)
                            let ink = hero ? Ink.red : c
                            let show = hero ? cover : 1 - ease(2.04, 2.51, f)
                            text(
                                token, .voice, 50, 0, (i % 2 == 0 ? -114 : 126) * (1 - open) + 13,
                                ink.alpha(show), 0.5)
                        }
                        glass(r, 288 * f + Double(i) * 73)
                    }
                    expose(ease(0.82, 0.98, slide)) {
                        rect(-92, 134, 184, 2, .dusk)
                        for x in [-82.0, 82] { bolt(pt(x, 210), 4, .sky, 0.41 * x) }
                    }
                }
            }
        }
        wipe(f, 1.954, 0.38, 324, -89) {
            powerLines(-1334 * f + 68, 126, 0.93, .coal, 1377)
            place(1449 - 464 * f - 822 * ease(1.11, 1.72, f), 213) {
                rect(-146, -307, 11, 235, .coal)
                rect(135, -307, 11, 235, .coal)
                rect(-176, -78, 352, 156, .coal)
                rect(-162, -63, 324, 126, .ivory)
                title("2017", .label, box(-121, -44, 242, 88), .coal, 0.112)
            }
        } incoming: {
            let x = 544 + 124 * cos(f * 3.2)
            let y = 391 + 115 * sin(3.7 * f) - 149 * (1 - ease(2.23, 2.67, f))
            place(x, y, 0.81 * cos(3.5 * f), 0.61 + 0.19 * sin(f * 2.74)) {
                moth(0.69 + sin(f * 22) * 0.78, 0.17, .ivory)
            }
        }
        streaks(f, 43, -1273, .pearl.alpha(0.27), drop: 0.02)
    }
}
