import Darwin

extension Canvas {
    func stutter(_ t: Double) {
        let f = t - VocalChop.get[0]
        let beat = VocalChop(t, VocalChop.get)
        let i = beat.index
        let leap = beat.attack
        let close = ease(0.96, 1.97, f)
        let drop = sin(2.93 * f)
        let pan = 126 * close

        rect(0, 0, 1920, 1080, .coal)
        let weight = 2.71 + 0.243 * drop + 0.099 * leap + 0.41 * close
        let turn = 0.032 * drop - 0.109 * close
        let position = pt(961, 540)
        camera(pt(pan, 0), position, weight, turn) {
            let count = i < 1 ? 1 : 2
            for j in -count...count {
                let a = Double(j)
                let y = 152 * a
                let slide = snap(0.33 + 0.168 * abs(a), 0.97 + 0.19 * abs(a), f)
                let shift = (1 - slide) * 457 * (a.sign == .minus ? 1 : -1)

                if j == 0 { continue }
                let x = shift + 19 * drop + 91 * leap * close
                let token = "   GET"
                place(x, y) {
                    board(
                        token, f - 0.29 - 0.23 * abs(a), j % 2 == 0 ? .lilac : .red, 0.018, "      ", 0.23,
                        false)
                }
            }

            if i == 0 {
                board("FORGET", f, .ivory, 0.045, "      ", 0.107, false)
            } else {
                let z = snap(0.06, 0.94, close)
                let s = Array("FORGET")
                for j in 0...5 {
                    let token = String(s[j])
                    let x = Double(j) * 100 - 250
                    let late = Double(j % 3) * 0.027
                    let phase = ramp(late, late + 0.151, beat.age)
                    let y = Double(j - 3) * 21 * z

                    place(x + (j < 3 ? -713 * z : 0), y) {
                        let c: Ink = j < 3 ? .ivory : (j == 5 ? .red : .ivory)
                        if j < 3 {
                            flap(token, token, 1, c)
                        } else if phase < 0.5 {
                            flap(token, " ", phase * 2, c)
                        } else {
                            flap(" ", token, phase * 2 - 1, c)
                        }
                    }
                }
            }
            for side in [-1.0, 1.0] {
                let y = side * (89 + 231 * close)
                rect(-811, y, 1622, 2.41, .red)
                rect(-811, y + 8 * side, 1622, 1.1, .lilac)
            }
        }
        if close > 0 {
            let x = 286 + 1183 * (1 - close)
            let y = 134 + 49 * beat.hat
            mask(box(0, 0, x, 1080)) {
                hatch(box(-187, y - 325, 2670, 1722), 36, 7, .red.alpha(close), -0.82, 143 * f)
            }
        }
    }

    func consonant(_ t: Double) {
        let b = VocalChop(t, VocalChop.stop)
        let f = t - VocalChop.stop[0]
        let i = b.index
        let step = Double(i) - (i == 0 ? 0 : 1 - snap(0, 0.073, b.age))
        let turn = 0.166 * sin(2.95 * f) + 0.049 * (step - 2)
        let ratio = 0.851 + 0.14 * b.attack + 0.041 * f
        let off = ease(1.41, 2.01, f)
        let shift = 19 * b.hat

        rect(0, 0, 1920, 1080, .coal)
        let mercury = Ink.coal.to(.blue, 0.21 + 0.44 * ease(0, 1.86, f))
        let focus = pt(940 + 137 * sin(f * 3.06), 471 + 19 * cos(f * 3.31) - 37 * b.attack - 33 * off)
        camera(.zero, focus, ratio, turn) {
            let r = box(-316, -420, 632, 840)
            for side in [-1.0, 1.0] {
                for k in (1...7).reversed() {
                    let u = Double(k) + frac(f * 1.11)
                    let x = side * (669 + 82 * (u - 1))
                    let presence = ease(1, 1.41, u) * (1 - ease(7.16, 8, u))
                    let y = side * (45 + 19 * u + shift) + 67 * sin(f * 5 + u)
                    let z = 1 - 0.065 * u

                    place(x, y, 0, z) {
                        let ink: Ink = side > 0 ? .scarlet : .pearl
                        contour("T", .headline, r, ink.alpha(0.69 * presence), 6)
                    }
                }

                let p = (side < 0 ? -587.0 : 666.0) + 238 * off
                rect(-1213, p, 2426, 13, .red)
                for j in -20...20 {
                    let x = Double(j) * 86 + wrap(744 * f, 86)
                    rect(x, p + 21 * side, 44, 36 * side, .ivory)
                }
            }
            rect(-348, -451, 696, 902, mercury)
            let stencilBox = r.offsetBy(dx: 137 * off, dy: 0)
            title("T", .headline, stencilBox, .ivory)
            stencil("T", .headline, stencilBox) {
                rect(-390, -519, 853, 1046, .red)
                hatch(box(-416, -502, 933, 1084), 26, 6, .wine, 0.41, 113 * f)
                for h in -3...3 {
                    let y = Double(h) * 272 + wrap(f * 554, 272)
                    rect(-421, y - 78, 861, 136, .ivory)
                    rect(-421, y + 36, 861, 7, .red)
                    rect(-421, y + 61, 861, 17, .ivory)
                }
            }
            contour("T", .headline, stencilBox, .ivory, 9)
            let amount = 340 * b.attack * (i % 2 == 0 ? 1 : -1)
            let y = Double(i) * 127 - 263
            if abs(amount) > 1 {
                mask(box(-918, y, 1836, 128)) {
                    rect(-918, y, 1836, 128, .coal)
                    title("T", .headline, stencilBox.offsetBy(dx: amount, dy: 0), .red)
                }
            }
        }
        let a = ease(1.76, 1.991, f)
        if a > 0 {
            for i in -1...8 {
                let y = Double(i) * 137
                let w = 2191 * snap(0.024 * Double(i), 1, a)
                rect(i % 2 == 0 ? 0 : 1920 - w, y, w, 138, .red)
            }
        }
    }
}
