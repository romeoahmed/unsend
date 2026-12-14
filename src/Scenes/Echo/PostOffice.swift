import Darwin

extension Canvas {
    private func example(_ n: Int, _ t: Double, _ age: Double, _ enter: Double) {
        let left = ["I", "WE", "YOU"][n]
        let right = ["ME", "US", "YOU"][n]
        let hue: Ink = n == 2 ? .red : .navy
        let solve = snap(n == 2 ? 0.766 : 0.267, n == 2 ? 1.09 : 0.62, age)
        let roll = 0.034 * cos(t * 2.84 + Double(n) * 4.21)
        let x = 1074 * (1 - enter)
        let w = [44.0, 199, 271][n]
        let v = n == 2 ? 295.0 : 202.0

        place(x, 0, roll) {
            rect(-469, -104, 949, 246, .coal)
            rect(-485, -124, 947, 246, .ivory)
            frameLine(box(-458, -104, 898, 208), 4, hue)
            for j in -3...3 {
                disc(-482, Double(j) * 34, 7, .coal)
                disc(462, Double(j) * 34, 7, .coal)
            }
            let from = box(-249 - w * 0.5, -67, w, 134)
            title(left, .headline, from, .coal)
            arrow(pt(-79, 0), pt(61, 0), 31, .red)
            if n == 2 && solve < 1 {
                title("?", .headline, box(177, -67, 79, 134), .red.alpha(1 - solve))
            }
            if solve > 0 {
                let width = 1 + 0.42 * (1 - solve)
                place(236, 0, -0.12 * (1 - solve), width) {
                    mask(box(-v / 2 - 16, -83, (v + 32) * solve, 166)) {
                        title(right, .headline, box(-v / 2, -66, v, 132), hue)
                    }
                }
            }
        }
    }

    func receipt(_ t: Double) {
        let f = t - Echo.receipt
        let k = EchoBeat(t)
        let pan = ease(0.1, 1.73, f)
        let disappear = ease(3.54, 3.991, f)
        let red = Ink.wine.to(.red, 0.41 + 0.081 * k.bloom)

        rect(0, 0, 1920, 1080, red)
        let background = pt(475 + 179 * pan, 467)
        for i in 1...10 {
            let r = Double(i) * 112 + wrap(94 * f, 112)
            ring(background, r, 3.9, .coal.alpha(0.28))
        }
        for j in 0...11 {
            let a = Double(j) * tau / 12 + f * 0.19
            let d = dir(a)
            line(background + d * 277, background + d * 1152, 1.52, .wine)
        }
        let p = pt(424 + 83 * pan - 581 * disappear, 554)
        let r = 511 + 19 * k.low
        disc(p, r + 9, .coal)
        circleMask(p.x, p.y, r) {
            gradient(.navy, .lake, pt(314, 101), pt(594, 931))
            moon(pt(458, 419), 331, .ivory, shadow: .lilac)
            blocks(211 * f, 1216, 1.17, .navy, .lilac, seed: 958)
            var v = Pose(t)
            v.tilt = -0.21 + 0.25 * pan - 0.07 * cos(2.81 * t)
            v.gaze = 0.91 - 1.61 * ease(1.74, 1.97, f) + 0.84 * ease(2.71, 2.92, f)
            v.smile = 0.59 * ease(2.51, 3.61, f)
            v.tension = 0.36
            v.air = 0.68
            v.nod = 0.71 * cos(1.2 * f)
            v.reflection = 0.63 + 0.27 * k.bloom
            v.glow = 0.34
            v.beatWings(f) { 0.21 + 0.23 * cos($0 * 2.34) }
            v.blink(137.47, 0.08)
            v.blink(139.53)
            let z = 1.67 + 0.39 * pan + 0.037 * sin(.pi * (f - 0.32))
            v.rightProfile = true
            camera(v.eye, p + pt(117 - 34 * pan, -21), z, 0.04 * cos(2.48 * t)) {
                profileView(v, full: false)
            }
            ring(p, r - 19, 17, .coal.alpha(0.46))
            glass(box(-110, 0, 1090, 1080), f * 849)
        }
        ring(p, r - 11, 5, .ivory)
        for j in 0..<55 {
            let d = dir(Double(j) * tau / 55 + 0.377 * f)
            let q = p + d * (r - 31)
            disc(q, 5.71, .ivory)
        }
        let slips = [0.117, 0.828, 2.058]
        for (j, at) in slips.enumerated() where f >= at {
            let y = 234 + Double(j) * 272 + 13 * sin(f * 2.81 + Double(j))
            place(1378 + 17 * sin(f * 3.42) + 1389 * disappear, y, 0, 0.929) {
                example(j, t, f - at, snap(at, at + 0.618, f))
            }
        }
        place(326 - 811 * disappear, 914 + 14 * cos(f * 3.6), -0.123) {
            rect(-164, -72, 328, 144, .coal)
            title("2020", .label, box(-115, -43, 230, 86), .ivory, 0.084)
        }
        if f < 0.65 {
            let r = 1191 * (1 - snap(0, 0.65, f))
            disc(949, 533, r, .red)
            ring(949, 533, r * 0.83, 8, .ivory)
        }
        if disappear > 0 {
            let d = 2446 * disappear
            girder(1931 - d, d + 223, 139, .coal)
        }
    }

    private func dispatch(_ index: Int, _ chosen: Double) {
        let yes = index == 1
        let tone: Ink = yes ? .ivory : .lilac
        let accent: Ink = yes ? .red : .navy
        let word = yes ? "SEND" : "RETURN"
        let w = yes ? 281.0 : 379

        rect(-329, -209, 675, 454, .coal)
        rect(-342, -227, 674, 451, tone)
        for j in 0..<22 {
            let x = Double(j) * 31 - 331
            let c: Ink = j % 2 == 0 ? .red : .blue
            for y in [-225.0, 204] {
                polygon([pt(x, y), pt(x + 16, y), pt(x + 7, y + 18), pt(x - 9, y + 18)], c)
            }
        }
        rect(-309, -179, 613, 358, accent)
        rect(-301, -171, 597, 342, tone)
        rect(-301, -171, 142, 342, accent)
        title(yes ? "B" : "A", .headline, box(-273, -63, 87, 126), tone)
        let bounds = box(66 - w / 2, -73, w, 147)
        title(word, .headline, bounds, accent)
        if chosen > 0 {
            let k = 1 + 1.29 * (1 - chosen)
            if yes {
                place(41, 0, -0.26, k) {
                    let c = Ink.red.alpha(chosen)
                    ring(0, 0, 216, 15, c)
                    ring(0, 0, 190, 5, c)
                    for j in 0..<45 {
                        let d = dir(Double(j) * tau / 45)
                        line(d * 149, d * 179, 4, c)
                    }
                    line(pt(-148, 95), pt(-31, 158), 27, c)
                    line(pt(-38, 167), pt(213, -95), 27, c)
                }
            } else {
                line(pt(-266, 124), pt(256, -141), 12, .coal.alpha(chosen))
                line(pt(-266, -123), pt(256, 148), 12, .coal.alpha(chosen))
            }
        }
    }

    func preference(_ t: Double) {
        let f = t - Echo.preference
        let beat = EchoBeat(t)
        let win = snap(1.91, 2.26, f)
        let shut = ease(2.43, 3.028, f)
        let seal = ease(2.87, 3.49, f)
        let launch = ease(3.48, 4.0, f)
        let stamp = Score.hit(t, 142.927, 11) + Score.hit(t, 143.677, 13)

        rect(0, 0, 1920, 1080, .coal)
        let x = 1379 - 517 * ease(0, 3.91, f)
        let y = 437 + 72 * sin(2.2 * f)
        gradient(.navy, .dusk, pt(813, 0), pt(1226, 1080))
        for j in 0...66 {
            let z = Double(j) * 0.083
            let p = pt(x, y) + dir(z + f * 0.41) * (166 + 317 * z)
            place(p, z + f * 0.41) {
                rect(-129, -6, 265, 13, .lake.alpha(0.77))
                rect(-183, -6, 39, 13, j % 6 == 1 ? .red : .lake)
                rect(-159, 23, 317, 3, .sky.alpha(0.63))
            }
        }

        let y1 = 441 + 48 * sin(3.33 * f)
        let left = pt(517 - 1164 * shut, y1 - 196 * shut)
        let right = pt(1364 - 431 * shut, 494 + 39 * cos(2.69 * f) + 98 * shut)
        for i in 0...1 {
            let a = i == 0 ? left : right
            let enter = snap(0.064 + 0.34 * Double(i), 0.71 + 0.38 * Double(i), f)
            let z = (0.97 + 0.019 * beat.bloom) * (1 + (i == 0 ? -0.43 : 0.61) * shut)
            let angle = i == 0 ? -0.16 - 0.24 * shut : 0.11 - 0.136 * shut

            place(a.x, a.y - 933 * (1 - enter), angle, z) {
                dispatch(i, win)
            }
        }

        let plaque = bell(0.09, 0.51, 2.18, 2.76, f)
        if plaque > 0 {
            place(938, 875 + 355 * (1 - plaque), -0.047) {
                rect(-491, -101, 982, 202, .coal)
                rect(-479, -90, 958, 180, .ivory)
                rect(-466, -77, 243, 154, .red)
                title("2022", .label, box(-438, -39, 183, 78), .ivory, 0.021)
                impression(.preference, box(-199, -63, 633, 126), .coal)
            }
        }

        if seal > 0 {
            let radius = seal * (272 + 29 * stamp + 991 * launch)
            place(960, 540, -0.33 * seal, seal) {
                disc(0, 0, radius + 24, .coal)
                disc(0, 0, radius, .red)
                ring(0, 0, radius * 0.941, 11, .ivory)
                ring(0, 0, radius * 0.88, 5, .ivory)
                place(0, 0, -0.19 * t, 1 + 0.21 * stamp + 3.16 * launch) {
                    clasp(0, 0, 164, 0.37 * f)
                }
            }
        }
    }
}
