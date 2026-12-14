import Darwin

extension Canvas {
    // Each feed advances the stock one stop. A ring of white chads
    // comes off the three pins on the first downbeat with both inputs high.
    func punchTicket(_ t: Double) {
        let f = t - TicketPress.first
        let thump = Score.pulse(t)
        let turn = ease(10.51, 11.41, t)
        let macro = ease(11.46, 14.12, t)
        let zoom = 1.235 + 0.65 * turn + 0.872 * macro + 0.019 * thump
        let roll = -0.068 + 0.13 * turn - 0.154 * macro + 0.021 * sin(t * 5) * turn
        let row = Int(min(3, max(0, floor(f))))
        let strike = Score.hit(f, Double(row), 14)
        let pitch = TicketPress.spacing
        var feed = 0.0

        for j in 1...3 {
            feed += ease(Double(j) - 0.425, Double(j) - 0.042, f)
        }
        let pin =
            pt(853.9, 785.8).to(pt(983, 654), turn).to(pt(1023, 689), macro) + pt(
                34 * sin(t * 2.62), 12 * thump - 19 * strike) * turn
        let point = pin + dir(roll) * 79 * zoom
        rect(0, 0, 1920, 1080, .dusk)
        for i in -4...3 {
            let v = Double(i)
            place(960 + v * 212, 538, -0.086, 1 + 0.083 * v) {
                let y = wrap(1288 * t + 130 * v, 1041)
                rect(-76, -596, 166, 1205, .navy)
                for j in -4...5 { rect(-68, Double(j) * 120 - y * 0.115, 151, 51, .lake) }
            }
        }
        camera(pt(-100, 204 + pitch * feed), pin, zoom, roll) {
            ticket()
            let show = snap(10.69, 11.32, t)
            if show > 0 {
                place(-100, 204) {
                    mask(box(-461, 39, 921, 350 * show)) {
                        fanfold(f, feed)
                    }
                }
            }
            place(-100, 204 + pitch * feed) {
                // Keep the index pins fixed in camera space.
                stamp(f, row, show)
            }
        }

        if f > 3.095 {
            let k = snap(14.21, 15.11, t)
            let v = ease(15.09, 16.054, t)
            let dot = point.to(pt(960, 540), ease(14.21, 15.51, t))
            let r = (17 * zoom + 223 * k + 942 * v) * snap(14.15, 14.208, t)
            disc(dot, r, .coal)
            circleMask(dot.x, dot.y, r) {
                for i in 0...6 {
                    ring(dot, 57 + Double(i) * 62 + wrap(264 * f, 62), 4, .dusk)
                }
                place(dot, -0.04 + 0.12 * v, 0.17 + 0.61 * k + 4.31 * pow(v, 4)) {
                    cab(t, "NIGHT")
                }
            }
        }

        if t >= 15.87 { rect(0, 0, 1920, 1080, .coal.alpha(ease(15.89, 16.046, t))) }
    }

    private func fanfold(_ f: Double, _ feed: Double) {
        for j in 1...3 {
            place(0, Double(j) * TicketPress.spacing) {
                rect(-402, -36, 874, 108, .coal.alpha(0.28))
                rect(-420, -45, 868, 91, .ivory)
                for i in 0..<29 {
                    rect(-402 + Double(i) * 29, -45, 18, 1.67, .wine)
                }
                let index = Double(j)
                for s in [-1.0, 1.0] {
                    let x = 392 * s + 14
                    disc(x, 0, 11, .navy)
                    disc(x - 3, 3, 7, .coal)
                    line(pt(x - s * 32, -45), pt(x - s * 32, 43), 2, .red)
                }
                let imprint = f >= index
                let on = imprint ? j : 0
                perforations(on)
                if imprint {
                    let holes = TicketPress.holes(on)
                    let k = snap(index, index + 0.185, f)
                    for i in 0..<3 {
                        let x = Double(i) * 42 - 297
                        text(
                            holes[i] ? "1" : "0", .serial, 49, x, 18 + 12 * (1 - k),
                            i == 2 ? .red.alpha(k) : .navy.alpha(k), 0.5)
                        if i == 1 { rect(x + 18, -21, 2, 42, .red.alpha(k)) }
                    }
                    for i in 0...j {
                        let x = 217 + Double(i) * 31
                        rect(x, -20, 12, 41, i == j ? .red : .navy)
                    }
                } else {
                    for x in [-249.0, 241] { cross(pt(x, 0), 15, 1.4, .wine) }
                }
                let off = sat((index - feed) * 1.7)
                rect(-420, -45, 868, 89, .lake.alpha(0.35 * off))
                polygon([pt(-420, -45), pt(448, -45), pt(448, -45 + 35 * off)], .navy.alpha(0.16))
            }
        }
    }

    private func stamp(_ f: Double, _ row: Int, _ show: Double) {
        let lower = 1 - ease(3.033, 3.391, f)
        let age = f - Double(row)
        let step = frac(f + 0.5) - 0.5
        let test = bell(-0.155, -0.015, 0.018, 0.147, step)
        let depth = 387 * (1 - show * lower)
        let holes = TicketPress.holes(row)
        let ready = TicketPress.holes(max(0, min(3, Int(floor(f + 0.5)))))

        place(0, depth) {
            for s in [-1.0, 1.0] {
                let x = 149 * s
                polygon([pt(x, -14), pt(x, 25), pt(x - 15 * s, 5.5)], .red)
            }
            for i in 0...2 {
                let x = Double(i - 1) * 79
                let hit = ready[i]
                let y = (hit ? 65 : 18) * test
                place(x, 67 - y) {
                    rounded(box(-16, -13, 44, 166), 15, .navy.alpha(0.31))
                    rounded(box(-21, -21, 42, 171), 17, .coal)
                    rect(-13, -3, 26, 102, .sky)
                    rect(-11, -3, 7, 102, .pearl)
                    disc(0, 0, 16, hit ? .red : .lake)
                    ring(0, 0, 13, 1.5, .ivory)
                    disc(0, 0, 5, hit ? .wine : .coal)
                }
            }
            rounded(box(-174, 98, 368, 263), 20, .navy.alpha(0.37))
            rounded(box(-187, 87, 374, 262), 20, .coal)
            rounded(box(-180, 94, 360, 238), 14, .dusk)
            rect(-135, 95, 270, 68, .navy)
            for j in 0..<3 {
                let x = Double(j - 1) * 79
                rect(x - 28, 101, 56, 11, ready[j] ? .red : .lake)
                rect(x - 23, 117, 46, 38, .coal)
                hatch(box(x - 22, 122, 44, 31), 14, 4, .lake, 0.23, 44 * f)
            }
            for x in [-157.0, 157.0] { bolt(pt(x, 118), 11, .sky, 6 * f) }
            rect(-180, 168, 360, 8, .red)
            hatch(box(-180, 191, 360, 63), 49, 17, .navy, -0.47, 68 * f)
        }
        if age > 0 && age < 0.56 {
            let open = snap(0.009, 0.29, age)
            for i in 0...2 where holes[i] {
                let x = Double(i - 1) * 79
                ring(x, 0, 21 + 58 * open, 3, .red.alpha(1 - open))
                for j in 0..<8 {
                    let a = Double(j) * tau / 8 + 1.31
                    let p = pt(x, 0) + dir(a) * (27 + 61 * open)
                    place(p, a, 1 - open) { rect(-9, -1.5, 18, 3, .coal) }
                }
                let x0 = x + (Double(i) - 0.32) * 173 * age
                let y = 715 * age * age - 415 * age
                let scrim = snap(0, 0.048, age) * (1 - ease(0.32, 0.56, age))
                place(x0, y, 12 * age + Double(i), scrim) {
                    oval(3, 5, 19, abs(17 * cos(17 * age)) + 1, .coal.alpha(0.44))
                    oval(0, 0, 19, abs(17 * cos(17 * age)) + 1, .red)
                    oval(0, 0, 16, abs(15 * cos(17 * age)) + 1, .ivory)
                }
            }
        }
    }
}
