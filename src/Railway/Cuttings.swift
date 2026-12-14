import CoreGraphics

extension Canvas {
    // The last pieces from the previous burst keep moving across the downbeat.
    func paperStream(_ t: Double, every period: Double, origin: CGPoint, count: Int, scale: Double) {
        let phase = wrap(t, period)
        if t >= period { scraps(phase + period, origin: origin, count: count, scale: scale) }
        scraps(phase, origin: origin, count: count, scale: scale)
    }

    // Letter-size cuttings carried off before she can finish the sentence.
    func scraps(_ t: Double, origin: CGPoint, heading: Double = 1, count: Int = 26, scale: Double = 1) {
        guard t > 0 else { return }
        for i in 0..<count {
            let id = i * 73
            let age = t - randomUnit(id + 7) * 0.65
            if age <= 0 || age >= 2.25 { continue }
            let w = randomUnit(id) * 32 + 12
            let velocity = 625 + randomUnit(id + 1) * 1100
            let v = age * velocity
            let wave = sin(age * 8 + randomUnit(id + 3) * tau)
            let y = (randomUnit(id + 4) - 0.51) * 0.59 * v - 0.0001 * v * v + wave * min(40, v * 0.09)
            let c: Ink = i % 5 < 2 ? .red : (i % 3 == 1 ? .sky : .ivory)
            let p = origin + pt(heading * v, y) * scale

            if p.x < -240 || p.x > 2160 { continue }
            let size = scale * snap(0, 0.15, age) * (1 - ease(1.93, 2.25, age))
            if size < 0.005 { continue }
            place(p, 0.28 * wave + age * Double(i % 4 - 2) * 3, size) {
                context.scaleBy(x: 1, y: 0.05 + abs(cos(5.6 * age + Double(i))))
                if i % 4 == 2 {
                    title(["t", "e", "o", "u"][i / 4 % 4], .voice, box(-w / 2, -w / 2, w, w), c)
                } else {
                    polygon([pt(-w, -0.2 * w), pt(w, 0), pt(0, 0.51 * w)], c)
                    polygon([pt(-w, -0.2 * w), pt(0, 0.51 * w), pt(-w * 0.74, 0.31 * w)], c.to(.coal, 0.48))
                }
            }
        }
    }
}
