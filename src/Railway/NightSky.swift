import CoreGraphics

extension Canvas {
    func star(_ p: CGPoint, _ r: Double, _ ink: Ink, _ angle: Double = 0) {
        place(p, angle) {
            shape(ink, 0, -r) {
                quadTo(0.14 * r, -0.13 * r, r, 0)
                quadTo(0.14 * r, 0.13 * r, 0, r)
                quadTo(-0.14 * r, 0.13 * r, -r, 0)
                quadTo(-0.14 * r, -0.13 * r, 0, -r)
            }
        }
    }

    // A long exposure of the sky, with the shutter moving around the pole.
    func firmament(_ t: Double, _ pole: CGPoint, _ spin: Double, _ exposure: Double, _ intensity: Double = 1)
    {
        guard intensity > 0 else { return }
        let visible = context.boundingBoxOfClipPath.insetBy(dx: -20, dy: -20)
        for i in 0..<410 {
            let seed = i * 17 + 44
            let z = randomUnit(seed)
            let radius = 47 + 1620 * sqrt(randomUnit(seed + 1))
            let theta = tau * randomUnit(seed + 2) + spin
            let p = pole + dir(theta) * radius
            let sweep = exposure * (0.2 + z)
            let reach = radius * sweep

            if !visible.insetBy(dx: -reach, dy: -reach).contains(p) { continue }
            let wave = 0.71 + 0.29 * cos(1.7 * t + Double(i) * 2.71)
            let ink: Ink = (i % 21 == 1 ? Ink.scarlet : Ink.frost).alpha((0.46 + 0.54 * z) * intensity)
            let r = 0.83 + 2.37 * z * z
            if sweep > 0 {
                pen(ink.alpha(0.6), 0.97 * r)
                context.addArc(
                    center: pole, radius: radius, startAngle: theta, endAngle: theta - sweep, clockwise: true)
                context.strokePath()
            }
            if i % 12 == 0 { star(p, r * 6.1 * wave, ink, 0.07 * t) } else { disc(p, r * wave, ink) }
        }
    }
}
