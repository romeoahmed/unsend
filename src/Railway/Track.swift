import CoreGraphics

extension Canvas {
    func railStrip(_ colour: Ink, steps: Int, project: (Double) -> (CGPoint, CGPoint)) {
        // Trace one rail outwards and the other back, sharing one contour.
        let last = 2 * steps + 1
        var outline = [CGPoint](repeating: .zero, count: last + 1)
        for i in 0...steps {
            let (left, right) = project(Double(i * i))
            outline[i] = left
            outline[last - i] = right
        }
        polygon(outline, colour)
    }

    // A travelling camera. The same centreline carries the rails, sleepers,
    // catenary and signal bridges. z increases down the line.
    func rightOfWay(
        _ t: Double, _ travel: Double, turn: Double, bank: Double,
        sun: Double, sign: String, scarlet: Bool = false,
        cabDepth: Double? = nil
    ) {
        let m = InstrumentalBeat(t)

        // The approach is seen through a windscreen. Keep the cutting
        // camera low for the signal run, and let only that lens jump on hits.
        let eye = cabDepth == nil ? 0.0 : 146.0
        let bump = cabDepth == nil ? m.kick : Score.swell(t)
        let horizon = pt(960 + turn * 112, 416 + eye * 0.57 + 47 * cos(t * 2.8) + 9 * bump)
        let focal = cabDepth == nil ? 691 - 47 * m.kick - 36 * m.strike : 660 + 9 * bump
        let lens = Lens(focus: horizon, focal: focal)
        let halfGauge = 177.0
        let railTop = 155.0
        let beam: Ink = scarlet ? .red : .lilac
        let rail: Ink = scarlet ? .ivory : .red
        let gap = 688.0
        let section = Int(floor(-travel / gap))
        let phase = wrap(-travel, gap)

        func bend(_ z: Double) -> Double {
            let s = z / 2660
            return turn * 0.28 * z * s / (1 + s) + 102 * sin(0.7 * s) * min(s, 1)
        }

        func project(_ x: Double, _ y: Double, _ z: Double) -> CGPoint {
            lens.project(x + bend(z), y + eye, z)
        }
        rect(0, 0, 1920, 1080, .coal)
        camera(horizon, horizon, 1.11, bank) {
            gradient(.navy, scarlet ? .red : .violet, pt(0, -55), pt(0, 461))
            moon(
                pt(1210 + turn * 226, 321 + 67 * cos(1.4 * t)), sun, scarlet ? .ivory : .red,
                shadow: .wine.alpha(0.6))
            place(-400, 0) {
                blocks(travel * 0.026, 532, 0.359, .dusk, .ice, seed: 835, span: 2940)
                blocks(travel * 0.066, 636, 0.64, .navy, .periwinkle, seed: 563, span: 2940)
            }
            rect(-609, horizon.y + 11, 3270, 1589, .coal)
            for side in [-1.0, 1.0] {
                ribbon(342 * side, 176, 684 * side, .navy)
            }
            for i in 0..<61 {
                let z = 71 + wrap(-travel, 122) + Double(i) * 122
                let h = z + 35
                polygon(
                    [
                        project(-265, 177, z), project(265, 177, z), project(265, 177, h),
                        project(-265, 177, h),
                    ],
                    scarlet ? .wine : .dusk)
                line(project(-265, 176, z), project(265, 176, z), 1152 / z, .lake)
            }

            func ribbon(_ x: Double, _ y: Double, _ w: Double, _ colour: Ink) {
                railStrip(colour, steps: 32) { depth in
                    let z = 77 + depth * 10.8
                    return (project(x, y, z), project(x + w, y, z))
                }
            }
            for side in [-1.0, 1.0] {
                ribbon(170 * side, 161, 20 * side, .lake)
                ribbon((halfGauge - 6) * side, railTop, 12 * side, rail)
                ribbon(184 * side, 156, 5 * side, .glint)
                ribbon(265 * side, 165, 5 * side, beam)
                ribbon(416 * side, 170, 41 * side, .dusk)
                ribbon(444 * side, 170, 7 * side, rail)
                ribbon(605 * side, -93, 9 * side, beam)
                ribbon(598 * side, -82, 8 * side, .coal)
                ribbon(26 * side, -321, 4 * side, .coal)
                ribbon(316 * side, -378, 5 * side, .coal)
            }

            func approachingTrain(_ z: Double) {
                // Anchor the cab at its wheel contacts.
                // The rail heads pass under the two shoes at (±201, 316).
                let contact = project(0, railTop, z)
                camera(pt(0, 316), contact, (halfGauge / 201) * lens.focal / z) {
                    oval(0, 317, 289, 14, .coal.alpha(0.73))
                    cab(t)
                }
            }

            // Draw the cab between the last bridge behind it and the first
            // bridge ahead. Rails and wheel contacts use the same projection.
            var approaching = cabDepth
            for i in (0...18).reversed() {
                let z = phase + Double(i) * gap
                if z < 101 { continue }
                if let depth = approaching, z < depth {
                    approachingTrain(depth)
                    approaching = nil
                }
                let id = i - section
                let scale = lens.focal / z
                let center = project(0, 0, z)
                let gantry = id.isMultiple(of: 4)
                let signal = id.isMultiple(of: 2)
                let pulse = (id - m.serial).isMultiple(of: 3)
                let paint: Ink = pulse ? rail : beam
                let x = gantry ? 528.0 : 639.0

                place(center, 0, scale) {
                    for side in [-1.0, 1.0] {
                        scope {
                            if side < 0 { mirror() }
                            rect(x - 32, -508, 68, 682, .coal)
                            rect(x - 21, -467, 11, 608, .lake)
                            rect(x - 12, -113, 26, 212, paint)
                            for j in 0...4 {
                                let v = Double(j) * 118
                                line(pt(x + 14, -471 + v), pt(x + 81, -372 + v), 10, .coal)
                                line(pt(x + 27, -369 + v), pt(x + 89, -473 + v), 9, .coal)
                            }
                            rect(x + 79, -475, 17, 621, .coal)
                            if signal {
                                rounded(box(x - 128, -273, 119, 179), 32, .coal)
                                for j in 0..<2 {
                                    let y = -225 + Double(j) * 84
                                    ring(x - 66, y, 34, 5, .dusk)
                                    let lit = (side > 0) == (j == 0)
                                    disc(x - 66, y, 26, lit ? .red : .lake)
                                    if pulse && lit { disc(x - 66, y, 17, .glint.alpha(0.93)) }
                                }
                            }
                            line(pt(x - 160, -403), pt(x, -207), 22, .coal)
                            line(pt(x - 60, -400), pt(x, -323), 5, .dusk)
                            rect(x - 120, 129, 213, 56, .navy)
                            rect(x - 125, 127, 214, 11, beam)
                        }
                    }
                    rect(-x - 68, -447, x * 2 + 136, 41, .coal)
                    rect(-x - 48, -395, x * 2 + 96, 13, .coal)
                    for j in -7...7 {
                        let a = Double(j) * 78
                        strip([pt(a, -395), pt(a + 41, -447), pt(a + 78, -395)], 7, .coal)
                    }
                    rect(-37, -440, 69, 92, .coal)
                    rect(-64, -350, 128, 24, .dusk)
                    if gantry {
                        rect(-x - 26, -549, x * 2 + 52, 112, .navy)
                        rect(-204, -603, 408, 211, paint)
                        rect(-190, -589, 380, 183, .coal)
                        title(sign, .label, box(-151, -560, 302, 119), .ice, 0.058)
                        for side in [-1.0, 1.0] {
                            rect(side * 404 - 111, -513, 222, 22, paint)
                            rect(side * 404 - 111, -481, 222, 6, paint)
                        }
                    }
                }
            }
            if let depth = approaching { approachingTrain(depth) }
            for i in 0..<62 {
                let j = randomUnit(i * 7 + 88)
                let z = wrap(-2.74 * travel + 11341 * j, 4316) + 213
                let x = (i % 2 == 0 ? 1.0 : -1.0) * (220 + 478 * randomUnit(i + 77))
                let y = 550 * randomUnit(i * 13 + 12) - 360

                line(project(x, y, z), project(x, y, z + 73 + 299 * j), max(0.8, 2947 / z), beam.alpha(0.6))
            }
        }
    }
}
