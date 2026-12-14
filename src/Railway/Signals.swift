import CoreGraphics

extension Canvas {
    func bolt(_ p: CGPoint, _ r: Double, _ c: Ink, _ a: Double = 0) {
        place(p, a) {
            disc(0, 0, r, .coal)
            disc(-r * 0.08, -r * 0.12, r * 0.76, c)
            rect(-0.61 * r, -0.17 * r, 1.16 * r, 0.25 * r, .navy)
        }
    }

    func lamp(_ energy: Double) {
        let level = sat(energy)
        let ink = Ink.coal.to(.red, level)
        disc(0, 0, 157, .coal)
        ring(0, 0, 144, 7, .dusk)
        ring(0, 0, 133, 2.2, .lake)
        disc(0, 0, 116, ink)
        let core = ink.to(.ivory, 0.13 * level)
        disc(0, 0, 98, core)
        circleMask(0, 0, 116) {
            for j in -12...12 {
                let i = Double(j)
                let y = 231 * i / 24
                line(pt(-124, y), pt(124, y), 2.25, .coal.alpha(0.21))
                line(pt(-124, y + 2.3), pt(124, y + 2.3), 1.25, .ivory.alpha(0.19 * level))
            }
            for i in 0...7 { ring(0, 0, 12.6 * Double(i + 1), 1.8, .wine.alpha(0.41 * level)) }
            shape(.ivory.alpha(level * 0.61), -86, -47) {
                quadTo(-58, -95, -2, -92)
                lineTo(-15, -74)
                quadTo(-55, -66, -69, -34)
            }
            disc(-76, -21, 5, .ivory.alpha(0.77 * level))
        }
        ring(0, 0, 119, 4, .navy)
        ring(0, 0, 111, 2, ink)
    }

    func crossing(_ active: Double) {
        rect(-37, 59, 77, 2162, .coal)
        for i in 0..<12 {
            let y = Double(i) * 158 + 243
            polygon([pt(-30, y), pt(29, y - 15), pt(29, y + 52), pt(-30, y + 73)], .frost)
        }
        rect(-37, 195, 16, 1840, .dusk.alpha(0.7))
        rounded(box(-190, -195, 380, 401), 58, .navy)
        rounded(box(-184, -188, 369, 381), 48, .coal)
        rounded(box(-175, -181, 350, 354), 48, .dusk)
        shape(.coal, -159, -31) {
            quadTo(-181, -186, 0, -176)
            quadTo(181, -186, 159, -31)
            lineTo(118, -16)
            lineTo(-119, -16)
        }
        for i in 0..<4 {
            let p = pt(i % 2 == 0 ? -147 : 147, i < 2 ? -149 : 146)
            bolt(p, 11, .sky, Double(i) + 0.61)
        }
        lamp(active)
        rect(-201, 94, 21, 53, .coal)
        rect(180, -94, 21, 131, .coal)
        for a in [-0.47, 0.47] {
            place(0, -430, a) {
                rect(-386, -55, 772, 110, .coal)
                rect(-376, -46, 752, 92, .ivory)
                rect(-362, -34, 724, 68, .red)
                for s in [-1.0, 1.0] { rect(245 * s - 43, -34, 86, 68, .ivory) }
                bolt(pt(-34, 0), 10, .dusk, 0.7)
                bolt(pt(34, 0), 10, .dusk, 0.9)
            }
        }
        place(0, 359) {
            rect(-133, -72, 266, 144, .coal)
            rect(-124, -63, 248, 126, .ivory)
            title("1854", .label, box(-96, -46, 192, 92), .coal, 0.023)
        }
    }

    func mast(_ x: Double, _ y: Double, _ height: Double, _ ink: Ink) {
        place(x, y, 0, height / 1080) {
            rect(-41, -64, 16, 1244, ink)
            rect(25, -64, 16, 1244, ink)
            for i in 0..<15 {
                let u = Double(i) * 82
                line(pt(-28, u), pt(28, u - 67), 7, ink)
                line(pt(28, u), pt(-28, u - 67), 7, ink)
            }
            rect(-358, -46, 712, 23, ink)
            rect(-236, 33, 470, 13, ink)
            line(pt(-310, -39), pt(0, 182), 12, ink)
            line(pt(310, -39), pt(0, 182), 12, ink)
            for i in 0..<4 {
                let a = Double(i) * 201 - 299
                rect(a - 6, -86, 12, 76, ink)
                for j in 0..<3 { rect(a - 22, Double(j) * 10 - 86, 44, 6, ink) }
            }
        }
    }
}
