import CoreGraphics

extension Canvas {
    func rosette(_ x: Double, _ y: Double, _ radius: Double, _ angle: Double) {
        // The accessory plate has seven outer petals, a smaller five-fold
        // spiral and a cluster of five pearls. Redraw the leading half of
        // the first petal last to close each weave seamlessly.
        place(x, y, angle, radius / 146) {
            context.setLineJoin(.round)
            disc(0, 1, 118, .lead)
            disc(0, 0, 112, .shadow)
            let outline = 4.2

            func petal(_ inner: Bool) {
                let width = inner ? 1.19 : 1.0
                scope {
                    context.scaleBy(x: width, y: 1)
                    inked(.silk, .plum, outline, -59, -11) {
                        cubicTo(-96, -53, -78, -122, -31, -142)
                        cubicTo(1, -158, 45, -141, 72, -96)
                        quadTo(41, -69, 19, -69)
                        cubicTo(6, -114, -39, -72, -34, -7)
                    }
                    shape(.periwinkle, -56, -16) {
                        cubicTo(-84, -43, -88, -110, -23, -134)
                        quadTo(-54, -119, -58, -94)
                        cubicTo(-28, -121, 13, -112, 46, -73)
                        lineTo(21, -72)
                        cubicTo(-18, -113, -36, -39, -37, -10)
                    }
                    shape(.shadow, -41, -17) {
                        quadTo(-48, -81, 3, -113)
                        quadTo(32, -108, 50, -85)
                        lineTo(23, -73)
                        quadTo(-13, -114, -36, -16)
                    }
                    shape(.ice, -65, -64) {
                        cubicTo(-63, -128, -5, -170, 48, -111)
                        quadTo(12, -129, -14, -111)
                        quadTo(-42, -97, -56, -51)
                        lineTo(-52, -88)
                    }
                    path(.ice, 3, -58, -36) { quadTo(-58, -86, -8, -109) }
                    path(.shadow, 1.76, -13, -108) { quadTo(15, -123, 41, -93) }
                }
            }
            for n in [7, 5] {
                let k = n == 7 ? 1.0 : 0.501
                let offset = n == 7 ? 0.0 : -0.34
                if n == 5 {
                    disc(0, 0, 66, .lead)
                    disc(0, 0, 57, .shadow)
                }
                place(0, 0, offset, k) {
                    for j in 0..<n {
                        place(0, 0, tau * Double(j) / Double(n)) { petal(n == 5) }
                    }
                    mask(box(-132, -159, 113, 158)) { petal(n == 5) }
                }
            }
            disc(0, 0, 34, .lead)
            for j in 0..<5 {
                place(0, 0, Double(j) * tau / 5 - 0.18) {
                    inked(.periwinkle, .lead, 2.8, 0, -1) {
                        cubicTo(-22, -1, -19, -38, 0, -35)
                        cubicTo(17, -36, 22, -7, 0, -1)
                    }
                    oval(-2, -21, 10, 12, .silk)
                    oval(-4, -19, 5, 8, .glint)
                }
            }
            disc(0, 0, 3.37, .glint)
        }
    }
}
