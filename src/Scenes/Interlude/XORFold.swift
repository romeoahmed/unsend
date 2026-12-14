import CoreGraphics

extension Canvas {
    func fold(_ t: Double) {
        let f = t - Interlude.fold
        let r = InstrumentalBeat(t)
        let rise = ease(1.46, 2.83, f)
        let plane = bell(2.21, 2.54, 3.05, 3.41, f)
        let spin = ease(0.47, 2.18, f)
        let printThrough = ease(3.04, 3.88, f)
        let focus = pt(947 - 40 * sin(2 * f), 538 + 183 * rise)
        let pitch = 1.51 - 1.13 * spin + 0.33 * ease(2.67, 4, f)
        var camera = Orbit(
            center: focus, yaw: 0.08 + 0.69 * spin + 0.07 * sin(2.8 * f), pitch: pitch,
            radius: 679 + 34 * r.kick + 22 * r.strike + 152 * spin, distance: 5.74)
        let square = [
            SIMD3<Double>(-0.5, -0.5, 0), SIMD3<Double>(0.5, -0.5, 0), SIMD3<Double>(0.5, 0.5, 0),
            SIMD3<Double>(-0.5, 0.5, 0),
        ]
        let points = square.map { SIMD3<Double>($0.x, $0.y, rise * abs($0.x - $0.y)) }
        let raw = points.map { camera.project($0) }
        let bounds = raw.reduce(CGRect.null) { $0.union(box($1.x, $1.y, 1, 1)) }
        let fit = min(1, 820 / bounds.height, 1177 / bounds.width)
        camera.radius *= fit
        camera.center = pt(1047 + 61 * rise, 540) + (focus - pt(bounds.midX, bounds.midY)) * fit
        gradient(.navy, .dusk, pt(938, 391), pt(1055, 1070))
        let face = points.map { camera.project($0) }
        fade(1 - printThrough) {
            for i in -10...10 {
                let x = Double(i) / 4
                line(
                    camera.project(SIMD3<Double>(x, -2.3, -0.01)),
                    camera.project(SIMD3<Double>(x, 2.3, -0.01)), 2,
                    .lake.alpha(0.56))
                line(
                    camera.project(SIMD3<Double>(-2.3, x, -0.01)),
                    camera.project(SIMD3<Double>(2.3, x, -0.01)), 2,
                    .lake.alpha(0.56))
            }

            let floor = square.map { camera.project($0) }
            let shadow = points.map {
                camera.project(SIMD3<Double>($0.x + 0.04 + 0.12 * $0.z, $0.y + 0.09 + 0.1 * $0.z, -0.01))
            }
            polygon(shadow, .coal.alpha(0.73))
            strip(floor, 4, .lake, closed: true)
            for (i, colour) in [(1, Ink.periwinkle), (3, Ink.ivory)] {
                let v = face[i]
                let ink = colour.to(i == 1 ? .red : .scarlet, ease(2.94, 3.55, f))
                polygon([face[0], v, face[2]], ink)
                let center = face[0].to(face[2], 0.5)
                let close = 0.73 * printThrough
                let fold = v.to(center, close * 0.36)
                let a = face[0].to(face[2], 0.15 + 0.19 * r.strike)

                polygon([a, fold, center], .violet.alpha(0.18 + 0.25 * rise))
                cut([face[0], v, face[2]]) {
                    for j in 1..<8 {
                        let k = Double(j) / 8
                        for side in [0, 2] {
                            let p = face[side].to(v, k)
                            let q = face[2 - side].to(face[side], k)
                            line(p, q, 1.66, .dusk.alpha(0.33))
                        }
                    }
                    if f > 0.17 {
                        let age = wrap(f - 0.18, 0.50)
                        let p = v.to(face[0], age * 2)
                        let q = v.to(face[2], age * 2)
                        line(p, q, 11, .ivory.alpha(0.57 * (1 - age * 2)))
                    }
                }
                line(v, floor[i], 5, .red)
                ring(floor[i].x, floor[i].y, 26, 3, .red)
                strip([face[0], v, face[2]], 6, .coal)
            }
            line(face[0], face[2], 5, .coal)
            for j in 0...23 {
                let a = Double(j) / 24
                line(face[0].to(face[2], a), face[0].to(face[2], a + 0.022), 3, .ivory)
            }
            if plane > 0 {
                let pl = square.map { camera.project(SIMD3<Double>($0.x * 1.66, $0.y * 1.66, 0.5)) }
                polygon(pl, .red.alpha(0.23 * plane))
                strip(pl, 6, .scarlet.alpha(plane), closed: true)
                for i in 1...11 {
                    let u = Double(i) / 12
                    line(pl[0].to(pl[1], u), pl[3].to(pl[2], u), 2, .red.alpha(plane * 0.8))
                }
            }

            for i in 0...3 {
                if printThrough > 0 && !i.isMultiple(of: 2) { continue }
                let p = face[i]
                let c: Ink = i % 2 == 0 ? .pearl : .red
                let z = 1 + 0.48 * Score.hit(f, InstrumentalBeat.offsets[i], 9)
                disc(p, 56 * z, .coal)
                disc(p, 39 * z, c)
                ring(p, 48 * z, 2, c)
            }
        }
        let tag = 1 - ease(2.96, 3.27, f)
        if tag > 0 {
            place(246, 172, -0.071, tag) {
                rect(-187, -95, 374, 190, .coal)
                rect(-175, -84, 350, 168, .ivory)
                let label = box(-153, -43, 306, 86)
                let split = label.minX + label.width * ease(0.18, 0.38, rise)
                mask(box(split, -43, label.maxX - split, 86)) { impression(.xor, label, .coal) }
                mask(box(label.minX, -43, split - label.minX, 86)) { impression(.crease, label, .coal) }
                rect(-175, 60, 350, 15, .red)
                bolt(pt(-165, -74), 9, .lake)
                bolt(pt(165, -74), 9, .lake)
            }
        }

        if printThrough > 0 {
            let k = printThrough
            let c = face[0].to(face[2], 0.5).to(pt(960, 542), k)
            let size = 2.8 + 0.19 * r.strike
            let a = 0.43 + 0.80 * sin(tau * 4 * f) * k - 0.28 * r.strike

            rect(0, 0, 1920, 1080, .navy.alpha(k * k))
            place(c, -0.05 * k, size * k) {
                moth(a, (-0.171 + 0.26 * cos((f - 4) * 3.13)) * k, .red, 0.35 + 0.31 * sin((f - 4) * 4.72))
            }
            for (i, side) in [(3, -1.0), (1, 1.0)] {
                let angle = a + (-0.171 + 0.26 * cos((f - 4) * 3.13)) * k * side
                let pitch = 0.35 + 0.31 * sin((f - 4) * 4.72)
                let wing =
                    c + pt(side * 125 * cos(angle), -51 * cos(pitch) - 125 * sin(angle) * sin(pitch)) * size
                let dot = face[i].to(wing, k)
                let q = sin(k * Double.pi)
                let edge = face[0].to(c + pt(side * 76, -141), k)
                let lower = face[2].to(c + pt(side * 42, 107), k)

                polygon([edge, dot, lower, c], .red.alpha(q))
                line(edge, dot, 3, .ivory.alpha(q))
                line(lower, dot, 3, .wine.alpha(q))
                disc(dot, mix(56, 39, k), .coal.alpha(1 - k * k))
                disc(dot, mix(39, 27, k), .red.to(.ivory, k).alpha(1 - k * k))
                ring(dot, mix(48, 33, k), 2, .red.alpha(1 - k))
            }
        }
    }

    func flight(_ t: Double, outside: Bool) {
        let r = InstrumentalBeat(t)
        let u = t - Interlude.flight
        let high = ease(0.42, 2.64, u)
        let dip = sin(4.2 * u)
        let f = 1 - snap(0, 0.66, u)
        let end = ease(2.72, 4.04, u)

        if !outside {
            let lens = Lens(focus: pt(690 + 111 * dip, 485 + 72 * cos(u * 3.2)), focal: 571)
            camera(lens.focus, lens.focus, 1.19, -0.081 + 0.186 * sin(2.81 * u)) {
                aisle(t, lens, u * 1048, 0.41 - 0.23 * r.strike)
            }
            rect(0, 0, 1920, 1080, .navy.alpha(f))
        } else {
            night(u, 1541, pt(349, 404), 376)
            train(front: 2199 - (u - 1.94) * 3686, top: 452, scale: 1.32)
            rect(0, 0, 1920, 1080, .coal.alpha(0.19))
            var p = Pose(t)
            p.air = 1.02
            p.drift = 0.36
            p.beatWings(u) { 0.32 + 0.62 * ease(2.72, 4.04, $0) }
            p.extend(u) { 0.23 + 0.68 * ease(2.72, 4.04, $0) }
            p.tilt = 0.09 * end
            p.gaze = -0.87
            p.blink(62.48)
            p.glow = 0.32 + 0.36 * r.strike
            illuminated(0.11, 0.22, 3561 - u * 901) {
                camera(
                    pt(295, 544), pt(2161 - 891 * snap(2.08, 3.31, u), 772 - 69 * end), 1.08 + 0.12 * end,
                    -0.11 + 0.1 * end
                ) {
                    profileView(p)
                }
            }
        }
        let size = 0.74 + 2.06 * f + 0.19 * r.strike + 0.14 * sin(3.28 * u)
        let bank = bell(1.89, 2.45, 2.82, 3.49, u)
        let center = pt(
            960 + 278 * sin(3.07 * u) * (1 - f) - 408 * end - 331 * bank,
            542 + 158 * dip - 131 * high + 63 * end - 29 * bank)
        let head = -0.05 + 0.43 * sin(4 * u) + 1.03 * high + 0.39 * end
        let flap = 0.43 + 0.80 * sin(tau * 4 * u) - 0.28 * r.strike
        for i in 0..<22 {
            let j = Double(i)
            let k = frac(t * 1.43 + randomUnit(i))
            let q = center + pt(-k * (400 + 488 * high), 64 * sin(j) + 147 * k * sin(j * 2 + t * 4))
            place(q, t * 2 + j * 4, 1 - k) {
                polygon([pt(-12, 0), pt(0, -6), pt(25, 3)], i % 4 == 0 ? .ivory : .red)
            }
        }
        place(center, head, size) {
            moth(
                flap, -0.171 + 0.26 * cos(u * 3.13), .red, 0.35 + 0.31 * sin(u * 4.72),
                rim: ease(1.83, 2.17, u))
        }
        streaks(t, 46, 2142, .lilac.alpha(0.55), drop: -0.061)
        if u > 3.61 {
            let r = ease(3.61, 4.02, u) * 1226
            let c = pt(1605, 497)
            circleMask(c.x, c.y, r) {
                rect(0, 0, 1920, 1080, .coal)
                ring(c, r - 16, 24, .red)
            }
        }
    }
}
