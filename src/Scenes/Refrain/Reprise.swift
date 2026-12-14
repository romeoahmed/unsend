import Darwin

extension Canvas {
    // The closing seal and the rose over her ear occupy the same circle.
    // Pull through the strands of hair to the side of the last train.
    func reprise(_ t: Double) {
        let f = t - Refrain.forget
        let at = Refrain.lyric
        let beat = Score.pulse(t, fall: 11.4)
        let hat = Score.pulse(t, phase: Score.hat + 0.375, fall: 18)
        let turn = snap(0, 0.87, f)
        let travel = ease(1.39, 3.81, f)
        let first = pt(1334 + 98 * sin(f * 3.21), 581 + 54 * cos(4.21 * f))
        let last = pt(1432 + 22 * cos(f * 3.57), 476 + 29 * sin(f * 2.9))
        let vanish = ease(4.34, 4.78, f)
        var p = Pose(t)
        p.tilt = -0.14 + 0.19 * ease(0.16, 1.31, f) + 0.058 * travel + 0.05 * travel * sin(tau * f)
        p.air = 0.41 + 0.59 * turn + 0.43 * travel
        p.glow = 0.29 + beat * 0.48
        p.tension = 0.93 - 0.61 * travel
        p.gaze = -0.69 + 1.22 * ease(0.81, 1.23, f)
        let beatCycle = WingBeat(age: f + 0.191)
        p.drift = 0.26 + 0.32 * travel
        p.extend(f) { 0.12 + 0.51 * ease(1.39, 3.81, $0) + 0.28 * ease(3.64, 4.58, $0) }
        p.lid = ease(0.23, 0.64, f)
        p.sing(0.93)
        p.reflection = 0.69 + 0.27 * hat
        p.blink(146.83)

        // Leave air between the moving fringe and the perforated edge.
        let lead = 103 * bell(1.12, 2.505, 2.89, 3.82, f)
        let move = pt(960, 540).to(first, turn).to(last, travel) + pt(lead, 0)
        let flight = FlightPose(p, beatCycle)
        let opening = pt(289.76, 243.1).to(profileEyeCenter, turn)
        let anchor = flight.face(opening, p).to(pt(491, 372), travel * (1 - 0.627 * vanish))
        let angle =
            mix(-1.121, -0.093, turn) - 0.041 * travel + 0.102 * sin(2.11 * f) - flight.pitch * (1 - travel)
        let zoom =
            pow(7.5, 1 - turn) * 4.12 * pow(0.216, travel) * (1 - 0.014 * cos(2 * tau * f) + 0.934 * vanish)
        let distance = 1042 * f
        let sky: Ink = Ink.wine.to(.dusk, travel)
        gradient(.coal, sky, pt(960, 0), pt(914, 1032))
        let sun = pt(1132 + 290 * travel, 530 - 161 * travel)
        moon(sun, 457 + 56 * beat, .red, shadow: .navy)
        firmament(t, sun, 0.09 * f, 0.047, 0.33)
        blocks(-0.22 * distance, 1090 - 150 * travel, 0.59, .dusk, .sky, seed: 591)
        blocks(-0.35 * distance, 1614 - 228 * travel, 1.36, .navy, .red, seed: 2802)
        powerLines(-0.59 * distance, 836 - 158 * travel, 0.69, .coal)
        let y = 1303 - 533 * travel + 41 * cos(f * 2.23)
        train(front: -4920 + 721 * f, top: y, scale: 0.914, cars: 11)
        streaks(f, 153, -1838, .pearl.alpha(0.36), drop: 0.19)
        wipe(t, at[0] - 0.056, 0.27, 261, 39) {
            guard f > 0.093 else { return }
            let age = f - 0.099
            place(462, 537, 0.077 * sin(3.41 * f), 1 + 0.058 * beat) {
                let appear = snap(0, 0.31, age)
                let r = box(-352, -268, 656, 339)
                mask(box(-361, -381, 691 * appear, 501)) {
                    title("FOR", .headline, r, .ivory)
                }
                let s = box(-319, 106, 711, 328)
                contour("GET", .headline, s, .coal, 16)
                contour("GET", .headline, s, .red, 4)
                word("GET", .headline, s, .red, f - 0.581, 0.178)
                let hit = Score.hit(f, 0.58, 5)
                line(pt(-412 + 165 * hit, 88), pt(417, 88), 8, .ivory)
                if age > 0.84 {
                    mask(box(-367, 368 - 210 * hit, 824, 85)) {
                        title("GET", .headline, s.offsetBy(dx: 39 * beat, dy: 0), .wine)
                    }
                }
            }
        } incoming: {
            let u = t - at[0]
            let off = ease(3.16, 3.57, u)
            let focus = pt(503, 401 - 36 * sin(2.67 * u))
            let ratio = 0.983 - 0.117 * off + 0.013 * beat

            place(focus, -0.074 + 0.058 * sin(u * 3.37), ratio) {
                let slide = 999 * off
                let words = snap(-0.052, 0.133, t - at[1])
                let that = snap(-0.042, 0.125, t - at[2])
                let card = box(-409, -271 + slide, 844, 193 + 232 * words + 159 * that)
                let front = Ink.ivory
                let on = snap(0, 0.38, u)
                mask(box(-428, -364 + slide, 893 * on, 953)) {
                    rect(card.minX + 15, card.minY + 12, card.width, card.height, .coal)
                    rect(card.minX, card.minY, card.width, card.height, front)
                    rect(card.minX + 14, card.minY + 13, 10, card.height - 26, .red)
                    for j in -5...5 {
                        let x = card.midX + Double(j) * 75
                        for y in [card.minY, card.maxY] { disc(x, y, 8.6, .coal) }
                    }
                    for i in 0..<7 {
                        let ink = i == 6 ? Ink.red : Ink.coal
                        disc(14 + Double(i) * 54, -174 + slide, 9, ink.alpha(0.64))
                    }
                    word("the", .voice, box(-346, -228 + slide, 162, 94), .red, u)
                    word("WORDS", .headline, box(-351, -113 + slide, 709, 228), .coal, t - at[1], 0.145)
                    word("that", .voice, box(-341, 155 + slide, 219, 105), .red, t - at[2])
                    word("I", .voice, box(-81, 151 + slide, 79, 109), .coal, t - at[3])
                    let h = snap(0, 0.19, t - at[4])
                    if h > 0 {
                        rect(-398, 307 + slide, 794 * h, 189, .red)
                        word("NEED", .headline, box(-349, 325 + slide, 696, 151), .ivory, t - at[4], 0.166)
                    }
                }
            }
        }
        fade(ease(0.49, 0.81, turn)) {
            paperStream(f, every: 1.93, origin: pt(151, 565), count: 11, scale: 0.64)
            streaks(f, 54, -2308, .ivory.alpha(0.38), drop: 0.35)
        }
        illuminated(
            (0.088 + 0.048 * travel) * turn, 0.096 * turn, f > 0.48 ? 2760 - wrap(f * 1397, 3301) : nil
        ) {
            camera(anchor, move, zoom, angle) { glide(p, flight) }
        }
        pass(t, 147.048, 0.21, 151, 128)
    }
}
