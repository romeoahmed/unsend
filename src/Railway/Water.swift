import CoreGraphics

extension Canvas {
    func boat(_ ink: Ink, _ fold: Double) {
        polygon([pt(-161, -36), pt(161, -36), pt(72, 41), pt(-76, 41)], ink.to(.navy, 0.43))
        polygon([pt(-97, 2), pt(-3, -126 + 26 * fold), pt(104, 0)], ink)
        polygon([pt(-3, -126 + 26 * fold), pt(66, 16), pt(-4, 12)], ink.to(.lake, 0.57))
        polygon([pt(-161, -36), pt(38, 9), pt(-79, 41)], ink)
        polygon([pt(161, -36), pt(68, 42), pt(-79, 41)], ink.to(.ivory, 0.16))
        polygon([pt(-79, 41), pt(37, 10), pt(-4, 41)], ink.to(.navy, 0.36))
        line(pt(-157, -35), pt(8, 2), 3, .pearl)
    }

    func ripples(_ t: Double, _ y: Double, _ pole: Double, _ depth: Double, _ level: Double = 1) {
        for j in 0..<202 {
            let id = j * 51
            let a = randomUnit(id + 7)
            let z = a * a
            let phase = 1.3 * t + randomUnit(id) * tau
            let x = wrap(randomUnit(id + 2) * 2694 + 52 * t * z, 2694) - 342
            let v = y + z * depth + 6 * z * sin(phase)
            let size = (1 + z * 4) * (0.7 + 0.38 * cos(phase * 1.17))
            let len = 23 + (37 + 77 * z) * randomUnit(id + 1)
            let c: Ink = abs(pole - x - len / 2) < 175 + 241 * sqrt(z) ? .scarlet : .iris

            rect(x, v, len, size * 1.31, c.alpha(level * (0.05 + 0.58 * randomUnit(id + 3))))
            if j % 7 == 0 { rect(x + len + 19, v, len * 0.29, size, .ivory.alpha(0.51 * level)) }
        }
    }

    func ripple(_ p: CGPoint, _ age: Double, _ scale: Double, _ ink: Ink) {
        guard age > 0 && age < 2.34 else { return }
        let r = (18 + 318 * pow(age, 0.79)) * scale
        let v = r * 0.16
        let a = 1 - ease(0.19, 2.34, age)
        let w = 4 * a + 0.7
        let a1 = a * snap(0, 0.16, age)
        pen(ink.alpha(a1), w)
        context.strokeEllipse(in: box(p.x - r, p.y - v, 2 * r, 2 * v))
        pen(ink.alpha(a1 * 0.56), w * 0.4)
        context.strokeEllipse(in: box(p.x - r * 0.81, p.y - v * 0.81, 1.62 * r, 1.62 * v))
    }
}
