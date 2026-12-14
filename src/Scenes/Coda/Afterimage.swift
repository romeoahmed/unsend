import CoreGraphics

extension Canvas {
    private func ghosts(_ t: Double, _ origin: CGPoint) {
        let f = t - Refrain.release
        let delay = Refrain.echoDelay
        let onset = [Refrain.forget + delay] + Refrain.lyric.map { $0 + delay }
        let lines = ["Forget", "the", "words", "that", "I", "need"]
        let positions = [pt(0, -39), pt(1, 99), pt(141, 88), pt(5, 192), pt(217, 187), pt(290, 174)]
        let widths = [369.0, 111, 238, 151, 43, 194]
        let heights = [128.0, 64, 74, 67, 69, 79]
        let inc = 1 - ease(180.83, 181.94, t)
        let paper = Ink.pearl

        for j in 0..<lines.count {
            let age = t - onset[j]
            if age <= 0 { continue }
            let x = positions[j] + origin - pt(5.1 * age, 10 * age)
            let w = widths[j]
            let h = heights[j]
            let run = box(x.x, x.y, w, h)
            let weight = inc * (j == 0 ? 0.81 : 0.711)
            pieces(lines[j], .voice, run, paper.alpha(weight)) {
                i, _ in
                let u = Double(i)
                let shift = ease(u * 0.043, 0.38 + u * 0.043, age)
                let y = sin(u * 1.64 + f * 1.61)
                return (pt(21 * (1 - shift), 16 * (1 - shift) + 2.87 * y), 0.04 * y, 1, shift)
            }
        }

        let echo = Refrain.turns.map { $0 + delay }
        let words = ["you", "to", "to", "you"]
        for j in 0..<4 {
            let k = Double(j)
            let u = t - echo[j]
            let op = bell(0, 0.18, 0.57, 1.26, u)
            if op <= 0 { continue }
            let w = j == 1 || j == 2 ? 69.0 : 149
            let x = origin.x + [49.0, 227, 342, 458][j] - 57 * u
            let y = origin.y + 437 + k * 12 - 22 * u
            title(words[j], .voice, box(x, y, w, 66), paper.alpha(0.92 * op))
            rect(x, y + 54, w * (0.17 + 0.36 * u), 2.3, .red.alpha(op))
        }
    }

    func lastEchoes(_ t: Double, _ origin: CGPoint) {
        for j in 0..<4 {
            let at = Refrain.echoes[j] + Refrain.echoDelay
            let u = t - at
            let op = bell(0, 0.19, 0.44, 1.14, u)
            if op <= 0 { continue }
            let x = origin.x + 81 + 143 * Double(j) - 58 * u
            let y = origin.y + 171 - 47 * Double(j) - 41 * u
            let r = box(x, y, 136, 67)
            let opacity = 0.63 - 0.073 * Double(j)
            title("you", .voice, r, .pearl.alpha(op * opacity))
            star(pt(x + 157, y + 34), 9.6 * op, .pearl, 0.27 * (t - Refrain.release))
        }
    }

    func afterimage(_ t: Double) {
        let f = t - Refrain.release
        let dawn = ease(0, 1.34, f)
        let pull = ease(0, 4.9, f)
        let night = ease(4.9, 8.17, f)
        let slide = snap(0, 7.71, f)
        let horizon = 663 + 16 * sin(0.37 * f)
        let pole = pt(960, 540).to(pt(630 - 220 * pull, 353 + 29 * f), pull)
        let radius = 118 + 41 * pull - 21 * night
        let red = Ink.red.to(.wine, 0.3 + 0.53 * night)
        let view = box(-1, -1, 1922, 1082)

        gradient(.coal, .dusk, pt(510, 55), pt(517, 590))
        firmament(f, pole, 0.006 * f, 0.003, 0.34)
        rect(0, 0, 1920, 1080, .coal.alpha(1 - dawn))
        moon(pole, radius, red, shadow: .wine.alpha(dawn))
        expose(dawn) {
            blocks(43 * f, 736, 0.42, .dusk, .iris, seed: 861)
            blocks(51 * f, horizon + 137, 0.56, .navy, .red, seed: 881)
            for i in 0...17 {
                let x = Double(i) * 158 - wrap(162 * f, 158)
                rect(x, horizon - 28, 9, 33, .coal)
                rect(x - 12, horizon - 33, 32, 5, .coal)
            }
            rect(0, horizon - 37, 1920, 8, .coal)
            train(front: 3081 - 412 * f, top: horizon - 88, scale: 0.11, cars: 8)
            mask(box(0, horizon, 1920, 534)) {
                gradient(.navy, .coal, pt(130, horizon), pt(130, 1041))
                let bands = sound.spectrum(t)
                for j in bands.indices {
                    let power = bands[j]
                    let a = Double(j)
                    let h = 1 + 2 * power
                    let length = 13 + 0.81 * radius * power + 117 * power * power
                    let v = sin(4.03 * f + 1.9 * a)
                    let x = pole.x + 0.7 * a * v
                    let y = horizon + 0.06 * a * a + 1.68 * a + 1.71 * v
                    let c = red.to(.scarlet, 0.53 * power)

                    rect(x - length * 0.51, y, length, h, c.alpha(0.76 - 0.007 * a))
                }
                ripples(f, horizon, pole.x, 390, 0.47)
            }
            powerLines(273 * f, 283, 0.374, .coal, 3081)
            rect(0, 874, 1920, 7, .dusk)
            rect(0, 881, 1920, 19, .coal)
            for i in 0...17 {
                let x = Double(i) * 184 - wrap(462 * f, 184)
                rect(x, 878, 14, 302, .coal)
                rect(x + 13, 881, 2, 223, .navy)
            }
            rect(0, 926, 1920, 4, .coal)
            rect(0, 939, 1920, 3, .coal)
        }
        var p = Pose(t)
        p.air = 0.111 + 0.077 * night
        p.lid = ease(2.71, 4.07, f)
        p.blink(182.373, 0.299)
        p.tilt = mix(-0.14, 0.014, ease(2.2, 6.26, f))
        p.gaze = -2.11 + 0.8 * sin(f * 1.12)
        p.reflection = 0.16 + 0.59 * pull
        p.glow = 0.37
        p.sing(0.38)
        p.beatWings(f) { -0.37 + 0.061 * cos(3.13 * $0) }
        let reflection = ease(0.78, 3.851, f)
        let whereTo = pt(1151 + 158 * slide - 77 * night, 445 + 35 * cos(0.91 * f))
        expose(reflection * (0.33 + 0.24 * pull - 0.16 * night)) {
            camera(p.eye, whereTo, 4.63 - 1.69 * pull - 0.81 * night, -0.053 + 0.039 * pull) {
                profileView(p, full: false)
            }
        }
        expose(dawn) {
            rect(0, 0, 1920, 1080, .navy.alpha(0.184))
            glass(view, 148 * f + 1797)
            condensation(f, 0.71)
            reflections(f * 0.45, 947, 0.163)
            for sign in [-1.0, 1] {
                let y = sign > 0 ? 1121 - 117 * slide : -193 + 124 * slide
                rect(-44, y, 2017, 118, .coal)
                rect(-44, y + 24, 2017, 2, .lake)
                rect(-44, y + 29, 2017, 7, .dusk)
            }
        }

        let origin = pt(251 + 147 * slide, 259 + 10 * sin(f * 1.4))
        ghosts(t, origin)
        lastEchoes(t, origin)
    }
}
