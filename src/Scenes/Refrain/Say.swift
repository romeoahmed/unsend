import Darwin

extension Canvas {
    func say(_ t: Double) {
        let cue = Refrain.second
        let f = t - cue[0]
        let draw = ease(0, 1.81, f)
        let close = ease(1.981, 3.35, f)
        let kick = Score.pulse(t, fall: 11)
        let air = sin(3.38 * f)
        let move = pt(1277 - 361 * draw + 54 * air, 392 - 4 * draw - 78 * close)
        let scale = 2.91 - 1.23 * draw + 1.26 * close + 0.056 * Score.swell(t)

        gradient(.navy, .blue, pt(357, 186), pt(757, 1023))
        let moon = pt(1082, 512)
        for j in 0..<16 {
            let r = Double(j) * 117 + wrap(332 * f, 117)
            ring(moon, r, 6, .lilac.alpha(0.21))
        }
        disc(moon, 657 - 97 * draw + 61 * kick, .wine)
        for j in 0..<16 {
            let a = Double(j) * tau / 16 + f * 0.47
            let c = moon + dir(a) * (546 + 124 * cos(f * 4.13))
            let d = dir(a + 0.091) * 618
            line(c, c + d, 14, .red.alpha(0.5))
        }
        var p = Pose(t)
        p.air = 1.11 + 0.29 * air
        p.tilt = -0.126 + 0.17 * draw + 0.039 * air
        p.turn = -0.72 + 1.39 * draw - 0.86 * close
        p.nod = 0.8 - 1.33 * ease(0.05, 0.93, f) + 0.47 * close
        p.gaze = -4.29 + 8.38 * ease(0.82, 1.11, f) - 5.08 * ease(1.87, 2.12, f)
        p.glow = 0.43 + 0.21 * kick
        p.sing(1)
        p.tension = 0.63 - 0.44 * close
        p.worry = 0.216 + 0.53 * close
        p.yaw = -0.35 * (1 - ease(0.24, 1.45, f)) - 0.059 * close
        p.reflection = 0.77 + 0.21 * close
        p.blink(153.762, 0.057)
        p.blink(155.4, 0.03)
        illuminated(0.12, 0.21, 2390 - wrap(f * 1919, 3557)) {
            camera(pt(0, 329), move, scale, 0.055 * air) { drawPortrait(p) }
        }
        let dash = bell(cue[0], cue[0] + 0.14, cue[2] - 0.28, cue[2], t)
        if dash > 0 {
            place(309, 193 - 336 * (1 - dash), -0.18) {
                rect(-229, -118, 458, 236, .coal)
                title("the", .voice, box(-163, -76, 326, 152), .ivory)
            }
        }

        // Feed the line of type along the rail, clear of the sung mouth
        // and the space reserved for the optional subtitles.
        let enter = snap(0, 0.212, t - cue[1])
        let leave = ease(cue[4] - 0.176, cue[4], t)
        if enter > leave {
            place(960, 817, -0.036 + 0.016 * air, 1 + 0.013 * kick) {
                mask(box(-1024 + 2048 * leave, -104, 2048 * (enter - leave), 208)) {
                    rect(-1024, -98, 2048, 196, .coal)
                    title("WORDS", .headline, box(-787, -80, 817, 160), .ivory, 0.01)
                    word("that", .voice, box(69, -68, 416, 136), .ivory, t - cue[2])
                    word("I", .voice, box(494, -77, 177, 154), .red, t - cue[3])
                }
            }
        }

        if t >= cue[4] {
            let age = t - cue[4]
            let rise = snap(0, 0.21, age)
            let r = box(547, 737, 826, 160)
            mask(box(0, 718, 1920 * rise, 198)) {
                rect(0, 718, 1920, 198, .red)
                pieces("NEED", .headline, r, .ivory, 0.019) { i, _ in
                    let on = snap(0.028 * Double(i), 0.185 + 0.059 * Double(i), age)
                    return (pt(0, 228 * (1 - on)), 0.071 * (1 - on), 1, on)
                }
            }
        }

        if f < 0.391 {
            let r = 635 * (1 - ramp(0, 0.367, f))
            if r > 0.05 {
                place(959 - 551 * snap(0, 0.51, f), 524 + 693 * ease(0, 0.45, f), -0.18 + 3 * f, r / 186) {
                    disc(0, 0, 203, .ivory)
                    postmark(t - Refrain.stations[6])
                }
            }
        }
        mask(box(0, 0, 562, 1080)) {
            paperStream(f, every: 1.98, origin: pt(64, 373), count: 18, scale: 1.19)
        }
    }
}
