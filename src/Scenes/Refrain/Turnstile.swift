import Darwin

extension Canvas {
    // One split-flap sign bridges each pair of shots. It contracts to a
    // ticket on the drum hit and keeps singing over the incoming scene.
    func turnstile(_ t: Double, _ repeatPass: Bool) {
        let cut = repeatPass ? Refrain.listening[0] : Refrain.stations[0]
        let close = ease(cut, cut + 0.263, t)
        let out = ease(cut + 1.113, cut + 1.437, t)
        guard out < 1 else { return }
        let pivot = pt(960, 540)
        let tilt = (repeatPass ? 1.0 : -1.0) * (0.086 * close + 0.22 * out)
        let scale = (1 - 0.624 * close) * (1 - out)
        camera(pivot, pivot - pt(0, 64 * close + 617 * out), scale, tilt) {
            mask(box(0, 0, 1920, 1080)) { vanes(t, repeatPass, close) }
            if close > 0 {
                for side in [-1.0, 1] {
                    for i in 0..<9 {
                        disc(960 + side * 964, 60 + 120 * Double(i), 27 * close, .navy)
                    }
                }
            }
        }
    }

    private func vanes(_ t: Double, _ repeatPass: Bool, _ close: Double) {
        let marks = repeatPass ? Refrain.answer : Refrain.turns
        let b = VocalChop(t, marks)
        let f = t - marks[0]
        let sign: Double = repeatPass ? -1 : 1
        let focus = pt(960, 540)
        let angle = sign * (0.077 * sin(6.71 * f) - 0.091 * b.attack)
        let inks: [Ink] =
            repeatPass ? [.navy, .blue.to(.navy, 0.31), .wine, .navy] : [.coal, .wine, .navy, .red]
        let pan = ease(0.98, 1.31, f) * (1 - close)
        rect(0, 0, 1920, 1080, .coal)
        camera(.zero, focus, 1 + 0.097 * b.attack + 0.42 * pan, angle) {
            for j in max(0, b.index - 1)...b.index {
                let lag = t - marks[j]
                let flip = j == 1 || j == 2
                let entry = j == 0 ? 1 : snap(0, 0.106, lag)
                let z = 0.937 + 0.069 * Score.hit(lag, 0, 14)
                let travel = 2454 * entry
                let dx = sign * (1 - entry) * 1065
                let dye = inks[j]
                let c: Ink = j == 1 || j == 2 ? .ivory : (repeatPass ? .red : .ivory)
                let y = sin(11 * f) * 13
                let start = repeatPass ? -1227 : 1227 - travel
                mask(box(start, -827, travel, 1654)) {
                    rect(-1375, -871, 2750, 1742, dye)
                    for side in [-1.0, 1] {
                        let y = side * 365
                        for i in -11...11 {
                            let x = Double(i) * 198 - wrap(sign * 1118 * f, 198)
                            let a = side * (j == 2 ? -1 : 1)
                            let clearance = side < 0 ? 1 : 0.14 + 0.86 * ease(138, 354, abs(x))
                            arrow(pt(x - a * 67, y), pt(x + a * 67, y), 39, c.alpha(clearance))
                        }
                    }
                    place(dx, y, 0, z) {
                        let w = flip ? 934.0 : 1277
                        let r = box(-w * 0.5, -278, w, 556)
                        let word = flip ? "TO" : "YOU"
                        for side in [-1.0, 1] {
                            contour(
                                word, .headline, r.offsetBy(dx: side * (67 + 29 * b.attack), dy: 18 * side),
                                .ivory.alpha(0.41), 8)
                        }
                        separated(word, .headline, r, c, pt(93 * b.attack * sign, 0))
                        if flip {
                            let x = sign * (j == 1 ? -684.0 : 685.0)
                            star(pt(x, 0), 121, .scarlet, 4.47 * f)
                        } else {
                            let ink: Ink = repeatPass ? .ivory : .red
                            place(-9, 3, 0.21 * f, 0.54) {
                                moth(0.73 + 0.76 * sin(t * 18.8), 0.34, ink)
                            }
                        }
                    }

                    for side in [-1.0, 1] {
                        rect(-1264, side * 507 - 7, 2512, 15, .coal)
                        rect(-1264, side * 526, 2512, 5, .ivory)
                    }
                }
            }
        }
    }
}

extension Canvas {
    func detour(_ t: Double) {
        let b = VocalChop(t, Refrain.stations)
        let f = t - Refrain.stations[0]
        let wave = Double(b.index) + ease(0, 0.43, b.age)
        let distance = ease(0.1, 1.36, f)
        let focus = pt(524 + 404 * distance + 14.9 * wave, 449 + 93 * distance)
        let drop = ease(3.018, 3.44, f)
        let ratio = 1.48 - 0.611 * distance + 0.038 * b.attack + 0.92 * drop
        let target = focus.to(Routes.stations[13] + pt(-28, 33), drop)
        let angle = 0.07 * sin(f * 3.41) - 0.043

        rect(0, 0, 1920, 1080, .coal)
        gradient(.coal, .dusk, pt(761, 93), pt(671, 970))
        place(-513, -34, -0.32) {
            hatch(box(0, 0, 3191, 2827), 103, 7, .sky.alpha(0.36), 0.03, t * 241)
        }
        camera(target, pt(960, 540 - 47 * distance), ratio, angle) {
            let r = box(-26, 48, 1983, 1001)
            rect(-5, 76, r.width, r.height, .coal)
            mask(r) {
                gradient(.ivory.to(.lilac, 0.23), .ivory.to(.sky, 0.41), pt(945, 60), pt(1137, 1038))
            }
            frameLine(r.insetBy(dx: 21, dy: 27), 5, .navy)
            for j in 0..<7 {
                let x = 149 + Double(j) * 265
                path(.sky.alpha(0.6), 3, x, 90) { lineTo(x, 1004) }
                for k in 1..<14 { rect(x - 6, 90 + Double(k) * 64, 11, 3, .sky) }
            }
            for j in 0...10 {
                let y = Double(j) * 88 + 103
                line(pt(41, y), pt(1895, y), 2, .sky.alpha(0.31))
            }
            for (i, leg) in Routes.legs.enumerated() {
                let a = Routes.stations[leg.from]
                let b = Routes.stations[leg.to]
                let under = a.to(b, 0.53)
                let c = a + pt(119, 0)
                let d = b - pt(119, 0)
                let curve = { self.cubicTo(c, d, b) }
                path(.lake, 13, a.x, a.y, curve)
                path(.ivory, 5, a.x, a.y, curve)
                if let step = Routes.fastest.firstIndex(of: i) {
                    let show = ramp(0, 1, wave - Double(step) - 0.82)
                    if show > 0 {
                        let tip = cubic(a, c, d, b, show)
                        path(.red, 22, a) {
                            let p = a.to(c, show)
                            let q = quadratic(a, c, d, show)
                            self.cubicTo(p, q, tip)
                        }
                        let badge = bell(0, 0.13, 0.83, 1, show)
                        if badge > 0.001 {
                            place(tip, 0, badge) {
                                disc(0, 0, 44, .red)
                                arrow(pt(-19, 0), pt(18, 0), 17, .ivory)
                            }
                        }
                    }
                }

                for k in 0..<leg.cost {
                    let mid = under + pt((Double(k) - 0.5 * Double(leg.cost - 1)) * 14, 27)
                    disc(mid, 4, .dusk)
                }
            }

            // Dim dispatch lights try other branches as the route is found.
            for i in Routes.legs.indices where !Routes.fastest.contains(i) {
                let leg = Routes.legs[i]
                let k = frac((f * 1.773 + Double(i) * 0.61) / Double(leg.cost + 1))
                let a = Routes.stations[leg.from]
                let d = Routes.stations[leg.to]
                let p = cubic(a, a + pt(119, 0), d - pt(119, 0), d, k)
                disc(p, 13, .navy)
                disc(p, 7, .lilac)
            }

            let touched = Routes.stops
            for (j, p) in Routes.stations.enumerated() {
                let step = touched.firstIndex(of: j)
                let on = step.map { wave >= Double($0) } ?? false
                disc(p, 34, .coal)
                disc(p, 27, .ivory)
                disc(p, 19, on ? .red : .lake)
            }
            let arrival = bell(1.328, 1.546, 2.94, 3.21, f)
            place(1111, 159 - 396 * (1 - arrival)) {
                rect(-137, -62, 274, 124, .coal)
                title("2024", .label, box(-102, -42, 204, 84), .ivory, 0.066)
            }
            let word = VocalChop(t, Refrain.echoes)
            for j in 0...word.index {
                let n = min(j, 5)
                let p = Routes.stations[touched[n]]
                let sign: Double = p.y < 523 || j == 4 ? -1 : 1
                let age = t - Refrain.echoes[j]
                let size = snap(0, 0.137, age) * (j == 6 ? 1 : 1 - ease(2.978, 3.142, f))

                if size == 0 { continue }
                let x = 0.96 + 0.22 * Score.hit(t, Refrain.echoes[j], 9)
                if j == 6 {
                    place(p, -0.16, 0.88 * size) {
                        disc(0, 0, 191, .ivory)
                        postmark(age, "you", .red)
                    }
                } else {
                    place(p.x, p.y + sign * 117, 0.048 * sin(Double(j * 53)), size * x) {
                        rect(-121, -49, 242, 98, j == word.index ? .red : .coal)
                        title("YOU", .headline, box(-89, -37, 178, 74), .ivory)
                    }
                }
            }
        }
        turnstile(t, false)
    }
}
