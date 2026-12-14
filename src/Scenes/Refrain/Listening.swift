import CoreGraphics

extension Canvas {
    // A short strip of the real waveform. The longer shutters below show
    // a history of spectra. No procedural noise drives either trace.
    func traceSound(_ t: Double, _ r: CGRect, _ duration: Double, _ ink: Ink, _ width: Double) {
        let segments = 742
        let points = (0...segments).map { i in
            let u = Double(i) / Double(segments)
            let level = sound.sample(t + (u - 0.5) * duration)

            return pt(r.minX + u * r.width, r.midY - level * r.height * 0.5)
        }
        context.setLineJoin(.round)
        strip(points, width, ink)
    }

    private func tunnel(_ t: Double, _ f: Double, _ beat: VocalChop) {
        let pulse = Score.pulse(t, fall: 10)
        let phase = 2 * f
        let spin = f * 0.91 + 0.42 * sin(3.16 * f)
        let focus = pt(972 + 154 * sin(2.71 * f), 523 + 91 * cos(2.81 * f))
        let bright = Ink.lilac.to(.ivory, 0.86 * beat.attack)
        let centre = pt(960, 540)

        gradient(.coal, .navy, pt(251, 77), pt(1624, 991))
        firmament(t, focus, spin, 0.19, 0.74)
        let sun = 68 + 16 * pulse
        moon(focus, sun, .red, shadow: .navy)
        star(focus, 43 + 9 * beat.hat, .glint, spin)

        // The bend depends only on depth. Each rail crosses the same set
        // of rings, and all 64 bars on a ring share its centre.
        func ringCenter(_ z: Double) -> CGPoint {
            let center = centre.to(focus, 1 - exp(-0.79 * z))
            let bend = pt(sin(z * 0.71 + f * 2.8), cos(z * 0.68 + f * 2.17)) * (124 * sin(z * 0.33))
            return center + bend
        }

        let rings = (0..<53).map { i in
            let z = 0.44 + 0.19 * Double(i)
            return (center: ringCenter(z), twist: 0.19 * z, radius: 726 / z)
        }
        for j in 0..<20 {
            let angle = tau * (Double(j) / 20) + spin
            let rail = rings.map { $0.center + dir(angle + $0.twist) * $0.radius }
            let major = j.isMultiple(of: 5)
            strip(rail, major ? 7.4 : 2.23, major ? .wine : .lake.alpha(0.74))
        }

        let count = AudioAnalysis.bins
        for i in (0...10).reversed() {
            let z = 0.55 + Double(i) - frac(phase)
            if z < 0.39 { continue }
            let id = i + Int(phase)
            let ghost = 1 - ease(4.8, 10.1, z)
            let weight = ease(0.43, 0.86, z) * ghost
            if weight <= 0.003 { continue }
            let red = id % 3 == 1
            let c: Ink = red ? .red : bright
            let base = Ink.navy.to(c, 0.33 + 0.61 * weight)
            let r = 726 / z
            let center = ringCenter(z)

            func ray(_ u: Double) -> CGPoint { dir(tau * u + spin + 0.19 * z) }
            ring(center, r, 8 / z, base.alpha(weight))
            ring(center, 1.049 * r, 3.5 / z, base.alpha(0.81 * weight))
            let bars = weight * (1 - ease(6.32, 7.53, z))
            if bars > 0 {
                let historic = sound.spectrum(t - 0.097 * z)
                let inner = 726 * 1.064 / z
                for j in 0..<count {
                    let u = Double(j) / Double(count)
                    let v = u + 0.74 / Double(count)
                    let m = historic[j]
                    let outer = 726 * (1.047 + 0.32 * m * m) / z
                    let left = ray(u)
                    let right = ray(v)
                    let bar = [
                        center + left * inner, center + left * outer,
                        center + right * outer, center + right * inner,
                    ]
                    polygon(bar, base.alpha(bars * (0.33 + 0.64 * m)))
                }
            }

            for k in 0..<8 {
                let a = Double(k) / 8
                let dot = center + ray(a) * r
                disc(dot, 19 / z, .coal)
                disc(dot, 9 / z, base)
            }
        }
        if t >= Refrain.replies[0] {
            let h = beat.age
            let y = 538 + sin(3.11 * f) * 71
            let p = pt(948 + sin(3.19 * f) * 107, y)
            let size = 0.61 + 0.28 * snap(0, 0.22, h) + 0.074 * pulse
            let shift = sin(2.49 * f) * 0.112
            let alternate = beat.index.isMultiple(of: 2)
            let ink: Ink = alternate ? .ivory : .red

            place(p, shift, size) {
                let r = box(-362, -151, 724, 302)
                let offset = 77 * beat.attack
                for sign in [-1.0, 1] {
                    contour(
                        "YOU", .headline, r.offsetBy(dx: offset * sign, dy: offset * 0.57 * sign),
                        .lilac.alpha(0.72), 6)
                }
                contour("YOU", .headline, r, .coal, 18)
                title("YOU", .headline, r, ink)
                stencil("YOU", .headline, r) {
                    traceSound(t, box(-383, -92, 766, 189), 0.037, .coal, 7)
                }
            }
        }
        let a = 1.9 + spin * 1.41
        let fly = pt(960, 540) + pt(532 * cos(a), 298 * sin(a))
        place(fly, a + 0.81, 0.43 + 0.26 * (1 + cos(a))) {
            moth(0.62 + 0.73 * sin(17.1 * t), 0.33, .scarlet)
        }
    }

    func listening(_ t: Double) {
        let f = t - Refrain.listening[0]
        let beat = VocalChop(t, t < Refrain.replies[0] ? Refrain.listening : Refrain.replies)
        tunnel(t, f, beat)
        turnstile(t, true)
        let aperture = ease(3.48, 3.96, f)
        if aperture > 0 {
            let p = pt(960, 540)
            let r = 1226 * aperture
            disc(p, r, .red)
            star(p, 611 * aperture, .ivory, f * 1.86)
            ring(p, r + 46, 9, .ivory)
        }
    }
}
