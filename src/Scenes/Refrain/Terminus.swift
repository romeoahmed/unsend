import CoreGraphics

extension Canvas {
    private static let roofRays = (0..<AudioAnalysis.bins).map { band in
        dir(Double(band) / Double(AudioAnalysis.bins - 1) * 2.53 - 2.84)
    }

    // Time is the long axis of the station roof. The steel trusses are
    // displaced by the 64 bands heard at their respective sample times.
    private func canopy(_ t: Double, _ f: Double, _ lift: Double) {
        let lens = Lens(focus: pt(965 - 134 * lift, 527 + 66 * cos(f * 0.91)), focal: 687)
        let travel = f * 0.79
        var previous: [CGPoint]?
        for i in (0...23).reversed() {
            let u = Double(i) + frac(travel)
            let id = i - Int(travel)
            let presence = ease(0, 0.78, u) * (1 - ease(21.8, 23.95, u))
            let z = 881 + 229 * u
            let weight = 1 - u / 26
            let bands = sound.spectrum(t - 0.097 * u)
            let points = Self.roofRays.enumerated().map { band, ray in
                let value = bands[band]
                let height = 1428 + 816 * value * value + 98 * lift

                return lens.project(ray.x * 1680, ray.y * height, z)
            }
            if let previous {
                for j in stride(from: 0, to: points.count, by: 4) {
                    line(previous[j], points[j], 1.91, .sky.alpha(presence * weight))
                }
            }
            strip(
                points, id % 4 == 0 ? 5 : 2.1,
                Ink.lake.to(id % 5 == 0 ? .pearl : .red, weight).alpha(presence * (0.37 + 0.51 * weight)))
            previous = points
        }
    }

    func terminus(_ t: Double) {
        let f = t - Refrain.terminus[0]
        let rhythm = VocalChop(t, Refrain.terminus)
        let k = Score.pulse(t, fall: 11.4)
        let rise = ease(0, 1.84, f)
        let push = ease(2.19, 3.94, f)
        let pole = pt(1222 - 516 * rise, 611 - 211 * rise)

        gradient(.navy, .wine, pt(940, 112), pt(815, 826))
        firmament(f, pole, 0.024 * f, 0.015)
        let r = 671 - 261 * rise
        moon(pole, r, .red, shadow: .wine)
        let horizon = pt(960, 674 + 10 * sin(2.81 * f))
        let scale = 1.028 - 0.071 * rise + 0.016 * k + 0.6 * push
        let size = 0.142 + 0.374 * pow(f / 4, 1.7) + 2.81 * pow(push, 4)
        let thru = ease(3.63, 3.989, f)
        let aim = mix(731, 540 + scale * size * 194, ease(2.47, 3.75, f))

        camera(horizon, pt(960, aim), scale, 0.028 * cos(2.46 * f)) {
            place(-617, 0) {
                blocks(111 * f, 749, 0.61, .dusk, .lilac, seed: 441, span: 3391)
                blocks(278 * f, 918, 0.84, .navy, .red, seed: 197, span: 3252)
            }
            canopy(t, f, rise)
            let view = Lens(focus: horizon, focal: 701)
            rect(-428, horizon.y, 2914, 1207, .coal)
            for i in 0...21 {
                let z = 105 + Double(i) * 146 + wrap(-f * 2124, 146)
                let a = view.project(-224, 215, z)
                let b = view.project(224, 215, z)
                line(a, b, 1894 / z, .lake)
            }
            for a in [-1.0, 1.0] {
                for x in [196.0, 263, 471, 738] {
                    let width = x == 263 ? 19.0 : 11.0
                    let c: Ink = x == 196 ? .ivory : (x == 471 ? .red : .lake)
                    polygon(
                        [
                            view.project(a * x, 213, 85), view.project(a * x, 213, 6801),
                            view.project(a * (x + width), 213, 6801), view.project(a * (x + width), 213, 85),
                        ], c)
                }
            }

            for j in 0...6 {
                let d = Double(j) - 3
                let x = 960 + d * 249
                let active = j == rhythm.index
                rect(x - 7, 451, 14, 228, .coal)
                rect(x - 94, 619, 188, 87, .coal)
                let tone: Ink = active ? .ivory : .lake
                title("YOU", .headline, box(x - 72, 635, 144, 54), tone)
                disc(x, 583, 28, .coal)
                disc(x, 583, 17, active ? .red : .lake)
            }

            for side in [-1.0, 1.0] {
                let x = 960 + side * 617
                rect(x - 17, 125, 34, 657, .coal)
                rect(x + 18, 133, 6, 533, .lilac)
                for j in 0..<6 {
                    let y = 718 - Double(j) * 51
                    line(pt(x - 14, y), pt(x + 13, y - 39), 7, .dusk)
                }
            }

            let p = pt(959, 275 - 227 * push - 11 * sin(3.17 * f))
            let z = snap(0.06, 0.41, f)
            if z > 0.01 {
                place(p, 0, z) {
                    rect(-639, -120, 1278, 244, .coal)
                    frameLine(box(-625, -106, 1250, 216), 4, .ivory)
                    disc(-461, 1, 73, .red)
                    title("GPT", .label, box(-494, -42, 66, 22), .ivory, 0.067)
                    title("6.3", .label, box(-505, -6, 88, 45), .ivory, 0.036)
                    title("ASTRA", .headline, box(-283, -72, 566, 145), .ivory, 0.102)
                    let edge = pt(482, 0)
                    line(pt(396, 0), edge + pt(36, 0), 10, .ivory)
                    strip([pt(474, -43), edge + pt(36, 0), pt(474, 43)], 10, .ivory)
                    for side in [-1.0, 1.0] {
                        for y in [-79.0, 79] { bolt(pt(side * 596, y), 9, .lake, y) }
                    }
                }
            }

            let pos = horizon + pt((1 - thru) * 3.3 * sin(f * 4), -109 * size)
            place(pos, 0.011 * sin(f * 4.21), size) {
                camera(pt(0, -85), pt(0, -85), 1 + 4.53 * thru) {
                    cab(t, rhythm.index == 3 ? "YOU" : "ASTRA", 0.87 + 0.13 * k)
                    let dawn = ease(3.12, 3.89, f)
                    if dawn > 0 {
                        roundMask(box(-42, -171, 84, 203), 5) {
                            rect(-43, -174, 87, 210, .navy.alpha(dawn))
                            disc(0, -85, 42 * dawn, .red)
                            star(pt(0, -85), 30 * dawn, .ivory, f * 2.2 - 8.8)
                        }
                    }
                }

                if rhythm.index == 3 {
                    star(pt(0, -318), 48 + 57 * rhythm.attack, .glint, f * 2.91)
                }
            }

            let idx = min(rhythm.index, 6)
            let at = Refrain.terminus
            for i in 0...idx {
                let dt = t - at[i]
                let x = 211 + Double(i) * 249
                let y = 549 - 201 * dt
                let k = 1 - ease(0.23, 1.14, dt)

                if k > 0 {
                    star(pt(x, y), k * 37, .glint, f * 4.6)
                }
            }
        }
        let wipe = 1 - ease(0.001, 0.42, f)
        if wipe > 0 {
            disc(960, 540, 1221 * wipe, .red)
            star(pt(960, 540), 611 * wipe, .ivory, f * 1.86 + 4 * 1.86)
        }
    }
}
