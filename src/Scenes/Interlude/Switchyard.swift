import Darwin

extension Canvas {
    func relay(_ t: Double) {
        let r = InstrumentalBeat(t)
        let f = t - Interlude.relay
        let states = [0, 1, 4, 5, 2, 3, 6, 4, 7]
        let step = InstrumentalBeat.offsets.count { $0 <= f }
        let pattern = states[step]
        let previous = states[max(0, step - 1)]

        // The bits latch on the sample. The filament takes a few frames to glow.
        func charge(_ test: (Int) -> Bool) -> Double {
            mix(test(previous) ? 1 : 0, test(pattern) ? 1 : 0, snap(0, 0.092, r.age))
        }
        let output = charge { $0.nonzeroBitCount >= 2 }
        let gate = pattern.nonzeroBitCount >= 2
        let x = 1270 + 30 * sin(f * 2.6)
        let base = Ink.dusk.to(.red, output)
        let gap = 0.89 + 0.028 * r.kick + 0.023 * r.strike

        rect(0, 0, 1920, 1080, .coal)
        camera(pt(960, 540), pt(960, 540), gap + 0.142 * Score.hit(f, 0, 9), -0.126 + 0.20 * f / 2) {
            for i in 0..<6 {
                let radius = 418 + Double(i) * 87 + wrap(t * 268, 87)
                ring(x, 506, radius, 11, .navy)
            }
            let q = pt(x, 510)
            for j in 0..<3 {
                let y = 159 + Double(j) * 345
                let a = pt(363, y)
                let active = (pattern & (1 << j)) != 0
                let input = charge { $0 & (1 << j) != 0 }
                let ink = Ink.lake.to(.red, input)
                let b1 = pt(949, y)
                let b2 = pt(x - 636, q.y)

                for (width, c) in [(65.0, Ink.coal), (51.0, Ink.dusk), (28.0, ink)] {
                    path(c, width, -360, y) {
                        lineTo(a.x, y)
                        cubicTo(b1, b2, q)
                    }
                }
                if active {
                    let d = cubic(a, b1, b2, q, sat(r.age * 5.1))
                    ring(d, 42, 5, .red)
                    disc(d, 24, .glint)
                }
                place(a, 0, 0.91 + 0.06 * r.strike) { lamp(mix(0.15, 1, input)) }
                rect(104, y - 42, 88, 84, .ivory)
                title(active ? "1" : "0", .label, box(127, y - 29, 38, 58), .coal)
            }
            disc(q, 354, .navy)
            ring(q, 342, 13, .plum)
            ring(q, 386 + 18 * r.strike, 22, base)
            for i in 0..<48 {
                let a = Double(i) * tau / 48 + f * 0.58
                let v = dir(a)
                line(q + v * 321, q + v * (i % 4 == 0 ? 368 : 339), i % 4 == 0 ? 9 : 4, .lilac)
            }
            place(q, 0, 1.94) {
                lamp(mix(0.07, 1, output))
            }
            title(gate ? "1" : "0", .label, box(q.x - 85, q.y - 135, 170, 270), gate ? .ice : .lake)
            inscription(.threshold, box(545, 854, 488, 105))
            rect(545, 976, mix(77, 491, output), 6, Ink.lake.to(.red, output))
            title("1943", .label, box(1639, 93, 201, 76), .pearl, 0.017)
        }
    }

    func switchyard(_ t: Double) {
        let u = t - Interlude.switchyard
        let clock = InstrumentalBeat(t)
        let stops = Perceptron.changes
        let times = Perceptron.accents
        let j = min(stops.count - 1, times.count { $0 <= u })
        let previous = max(0, j - 1)
        let phase = j == 0 ? 0 : snap(times[j - 1], times[j - 1] + 0.18, u)
        let blade = stops[previous].boundary.to(stops[j].boundary, phase)
        let zoom = 0.934 + Score.hit(u, 0, 6) * 0.107 + clock.kick * 0.036
        let radius = 554.0
        let x = 907 + 89 * ease(0.09, 1.81, u)
        let roll = -0.127 + 0.26 * ease(0, 2, u)

        rect(0, 0, 1920, 1080, .navy)
        camera(.zero, pt(x, 540), zoom, roll) {
            for i in -10...10 {
                let y = Double(i) * 87
                line(pt(-1490, y), pt(1410, y), 2, .dusk)
                line(pt(y, -1108), pt(y, 1108), 2, .dusk)
            }
            for i in -5...5 {
                let y = Double(i) * 169
                let x = Double(i % 3) * 61
                let path = [
                    pt(-1471, y - 154), pt(-606 + x, y - 154), pt(-478 + x, y), pt(446 - x, y),
                    pt(571 - x, y + 132), pt(1393, y + 132),
                ]
                strip(path, 11, .dusk)
                strip(path.map { $0 + pt(0, 19) }, 2, .lake)
            }

            let w = blade.weights
            let length = max(0.00001, hypot(w.x, w.y))
            let normal = pt(w.x, -w.y) * (1 / length)
            let axis = normal * (-radius * blade.bias / length)
            let tangent = pt(-normal.y, normal.x)
            let a = axis - tangent * 2261
            let b = axis + tangent * 2261

            polygon([a, b, b + normal * 2518, a + normal * 2518], .wine.alpha(0.31))
            line(a, b, 59, .coal)
            line(a, b, 40, .red)
            for j in -17...17 {
                let p = axis + tangent * (Double(j) * 112 + wrap(505 * u, 112))
                line(p - normal * 16, p + normal * 16, 15, .wine)
            }
            line(a, b, 4, .ivory)
            for (i, s) in Perceptron.stations.enumerated() {
                let p = pt(s.at.x, -s.at.y) * radius
                let c: Ink = s.destination == 1 ? .red : .ivory
                let on = stops[j].selected == i
                disc(p, 48, .coal)
                ring(p, 42, 4, c)
                disc(p, 29, c)
                if on {
                    ring(p, 74 + clock.strike * 39, 7, .glint)
                    cross(p, 93, 3, .glint)
                }
            }
            title("1958", .headline, box(-805, -350, 258, 133), .ivory)
        }
        place(1590, 129, 0.12 * roll) {
            rect(-251, -71, 515, 144, .coal.alpha(0.89))
            rect(-251, -71, 9, 144, .red)
            impression(.separator, box(-213, -49, 444, 97), .ivory)
        }
    }
}

extension Canvas {
    func rush(_ t: Double) {
        let f = t - Interlude.rush
        let answer = f > 3
        let m = InstrumentalBeat(t)
        let a = sin(f * 2.59 + 0.33)
        let b = cos(f * 2.22)
        rightOfWay(
            t, 2752 * f + 663, turn: 2.6 * a, bank: 0.154 * b + 0.034 * m.strike, sun: 262 + 24 * m.kick,
            sign: answer ? "1958" : "1943", scarlet: answer)
    }
}
