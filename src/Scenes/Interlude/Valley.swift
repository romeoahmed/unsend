import CoreGraphics

extension Canvas {
    // A level set of (x² + 9y²) / 2 is an ellipse with a 3:1 axis ratio.
    private static let contourDirections = (0..<116).map { dir(tau * Double($0) / 116) }

    // The topographic rings, path and moving envelope use the same loss.
    func valley(_ t: Double) {
        let u = t - Interlude.valley
        let r = InstrumentalBeat(t)
        let settle = ease(0.73, 2.63, u)
        let plunge = ease(3.201, 4.099, u)
        let time = u * 4.0 + 0.092 * sin(tau * 4 * u)
        let step = Int(time)
        let start = Descent.sample(step)
        let end = Descent.sample(step + 1)
        let k = ease(0, 0.93, frac(time))
        let v = Descent.mark(mix(start.x, end.x, k), mix(start.y, end.y, k))
        let center = pt(784 + 183 * settle, 788 - 246 * settle)
        let yaw = -0.34 + 0.22 * u + 0.76 * settle + 1.3 * plunge
        let size = (329 + 32 * u + 175 * settle + 1285 * plunge) * (1 + 0.037 * r.kick)
        let orbit = Orbit(center: center, yaw: yaw, pitch: 0.86 + 0.69 * settle, radius: size, distance: 17)

        func project(_ p: SIMD3<Double>) -> CGPoint {
            orbit.project(SIMD3<Double>(p.x / 1.33, p.y * 1.55, p.z * 0.238))
        }
        rect(0, 0, 1920, 1080, .navy)
        for i in stride(from: 26, through: 1, by: -1) {
            let radius = 0.132 * Double(i)
            let height = radius * radius / 2
            let points = Self.contourDirections.map { direction in
                project(SIMD3(radius * direction.x, radius * direction.y / 3, height))
            }
            let c: Ink = i % 2 == 0 ? .dusk : .navy
            let light = 1 - ease(0.055, 0.23, abs(height - v.z))
            polygon(points, c.to(.wine, light))
            strip(
                points, i.isMultiple(of: 4) ? 3.2 : 1.6,
                i.isMultiple(of: 4) ? .periwinkle : .lake, closed: true)
            if i.isMultiple(of: 2) {
                let travel = 46 * t + Double(i) * 3
                let phase = frac(travel)
                for j in 0..<4 {
                    let index = (Int(travel) + j * points.count / 4) % points.count
                    let next = points[(index + 1) % points.count]
                    let tail = points[index].to(next, phase)
                    let head = next.to(points[(index + 2) % points.count], phase)

                    line(tail, head, 7.4, .red)
                }
            }
        }
        for j in 0..<24 {
            let a = tau * Double(j) / 24
            let arc = (0..<14).map { i in
                let r = 0.26 * Double(i)
                return project(Descent.mark(r * cos(a), r * sin(a) / 3))
            }
            strip(arc, 1.35, .lilac.alpha(0.52))
        }
        let centerDot = project(.zero)
        disc(centerDot, 25, .coal)
        ring(centerDot, 28, 4, .ivory)
        if step >= 0 {
            for i in 0...step {
                let a = Descent.sample(i)
                let b = i == step ? v : Descent.sample(i + 1)
                let arc = (0...12).map { j in
                    let f = Double(j) / 12

                    return project(Descent.mark(mix(a.x, b.x, f), mix(a.y, b.y, f)))
                }
                let h = project(a)
                strip(arc, 20, .coal)
                strip(arc, 11, .red)
                disc(h, 11, .ivory)
            }
        }

        let p = project(v)
        ring(p, 56 + 32 * r.strike, 6, .ivory)
        place(p, yaw - 0.29, 0.202 + 0.063 * r.strike + 0.029 * u) {
            letter(0)
            disc(0, 64, 28, .red)
        }
        if u < 2.9 {
            let z = snap(0, 0.21, u) - ease(2.46, 2.88, u)
            place(418, 911, -0.048, z) {
                inscription(.descent, box(-281, -66, 562, 132))
            }
        }
        if plunge > 0 {
            let s = p.to(pt(959, 540), plunge)
            let radius = 1448 * pow(plunge, 2.13)
            disc(s, radius, .coal)
            ring(s, radius + 8, 28, .red)
            ring(s, radius + 56, 6, .ivory)
        }
    }
}
