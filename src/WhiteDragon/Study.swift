import Darwin

extension Canvas {
    // Draw the same joints, ornaments and hems used by the camera. Alignment
    // marks show the shoulder, hip and floor across the three elevations.
    func study() {
        var resting = Pose(0.97)
        resting.air = 0.08
        resting.wings = 0.038
        threeAngles(resting)
    }

    private func threeAngles(_ pose: Pose) {
        rect(0, 0, 1920, 1080, .navy)
        gradient(.coal, .dusk, pt(904, 0), pt(981, 1129))
        let x = [356.0, 907, 1554]
        for y in [132.0, 316, 524, 959] {
            line(pt(61, y), pt(1859, y), 1, .sky.alpha(0.29))
            for end in [61.0, 1859] { cross(pt(end, y), 9, 1.56, .lilac) }
        }
        for center in x {
            let end = center == x[1] ? 962.0 : 954.0
            line(pt(center, 121), pt(center, 973), 1, .sky.alpha(0.285))
            oval(center, end, 217, 10, .navy)
        }
        oval(x[2], 933, 126, 12, .navy)
        disc(x[1], 334, 158, .red)
        camera(pt(0, 1135), pt(x[0], 959), 0.776) { frontView(pose) }
        camera(pt(298, 1336), pt(x[1], 959), 0.620) { profileView(pose) }
        camera(pt(0, 1319), pt(x[2], 959), 0.623) { backView(pose) }
        title("UNSENT", .headline, box(65, 43, 201, 49), .ivory, 0.003)
        line(pt(293, 48), pt(293, 91), 3, .red)
        text("GPT-CHAN   /   WHITE DRAGON", .label, 25, 319, 78, .ivory, 0, 0.147)
        text("02", .serial, 27, 1854, 77, .ivory, 1, 0.064)
        for (j, c) in [Ink.red, .wine, .coal, .dusk, .lake, .iris, .lilac, .silk, .ivory].enumerated() {
            rect(1436 + 39 * Double(j), 53, 34, 26, c)
        }
        for (j, s) in ["FRONT", "LEFT", "BACK"].enumerated() {
            let x0 = x[j]
            text(s, .label, 24, x0, 1029, .ivory, 0.5, 0.25)
            for d in [-1.0, 1] { rect(x0 + d * 95 - 12, 1018, 24, 2, .red) }
        }
    }

    // An uninterrupted performance from "Freeze" through "hear". On the
    // second line the two windows show the same vowel from different angles.
    func rehearsal(_ t: Double) {
        let f = t - Double(Edit.motion.lowerBound) / Double(Edit.fps)
        var p = Pose(t)
        let reach = bell(0.34, 2.21, 3.11, 4.41, f)
        let rest = bell(4.31, 5.31, 6.34, 8.38, f)
        let answer = bell(7.31, 9.36, 9.52, 11.24, f)
        p.extend(f) {
            0.736 * bell(0.34, 2.21, 3.11, 4.41, $0) + 0.73 * bell(7.31, 9.36, 9.52, 11.24, $0)
        }
        p.wings =
            0.034 + 0.62 * bell(0.11, 1.58, 2.97, 4.27, f) - 0.22 * rest
            + 0.58 * bell(7.34, 8.58, 9.17, 10.99, f) + 0.067 * sin(t * 5.51)
        p.air = 0.171 + 0.63 * reach + 0.29 * rest + 0.73 * answer
        p.yaw = -0.055 - 0.29 * reach - 0.52 * bell(4.61, 6.37, 6.59, 8.271, f)
        p.turn = -0.093 * reach - 0.182 * rest + 0.051 * answer
        p.gaze = -4.3 * bell(0.19, 1.33, 2.89, 3.68, f) - 5.1 * bell(4.43, 5.46, 6.16, 7.77, f)
        p.tilt = -0.112 * reach + 0.138 * rest - 0.091 * answer + 0.023 * cos(f * 3.53)
        p.nod = -0.63 * reach + 0.74 * rest - 0.37 * answer + 0.16 * sin(f * 2.61)
        p.tension = 0.76 * reach + 0.92 * rest + 0.136
        p.smile = 0.81 * ease(8.14, 11.37, f)
        p.lid = 0.94 - 0.093 * rest + 0.06 * answer
        p.glow = 0.33 + 0.207 * answer
        p.reflection = 0.175 + 0.17 * ease(1.09, 2.13, f)
        p.blink(20.427)
        p.blink(22.413, 0.126)
        p.blink(24.819, 0.172)
        p.blink(27.206)
        p.blink(30.718, 0.265)
        p.sing()

        let into = snap(23.97, 24.48, t)
        let out = snap(29.13, 29.673, t)
        let left = into * 1080
        let right = out * 1080

        if into < 1 || out > 0 {
            threeAngles(p)
        }
        if into > 0 && out < 1 {
            let tilt = 0.074 * sin(f * 1.72)
            let amount = ease(4, 9.75, f)
            let eyes = 548.0 - amount * 44
            let a = 1.65 + 0.393 * amount
            let b = 2.54 + 1.09 * amount
            mask(box(-2, right, 964, left - right)) {
                gradient(.coal, .dusk, pt(0, 0), pt(514, 1269))
                disc(481, 509, 392 - 67 * amount, .red)
                ring(481, 509, 431 - 81 * amount, 1.5, .ivory)
                camera(pt(0, 325), pt(483, eyes), a, tilt * 0.52) { drawPortrait(p) }
            }
            mask(box(960, 1080 - left, 962, left - right)) {
                gradient(.wine, .red, pt(1347, -190), pt(1920, 781))
                disc(1444, 509, 316 + 105 * amount, .navy)
                ring(1444, 509, 341 + 129 * amount, 1.65, .ivory)
                camera(p.eye, pt(1314, eyes - 11), b, -tilt * 0.42) { profileView(p, full: false) }
            }
            if into == 1 && out == 0 {
                rect(956, 0, 8, 1080, .coal)
            }
            if into < 1 || out > 0 {
                let travel = into < 1 ? left : right
                rect(-2, travel - 6, 964, 12, .ivory)
                rect(960, 1074 - travel, 962, 12, .ivory)
            }
        }
    }
}
