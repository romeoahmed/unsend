import CoreGraphics

extension Canvas {
    // The hem and its narrow lining follow the same quadratic folds.
    func ruffle(
        _ folds: [(CGPoint, CGPoint, CGPoint)], offset: CGPoint, border: [CGPoint],
        silk: Ink, lining: Bool = false
    ) -> CGPath {
        let edge = CGMutablePath()
        edge.move(to: folds[0].0)
        for (_, control, tip) in folds { edge.addQuadCurve(to: tip, control: control) }

        context.addPath(edge)
        lineTo(edge.currentPoint + offset)
        for (start, control, _) in folds.reversed() { quadTo(control + offset, start + offset) }
        fill(.periwinkle)
        context.fillPath()
        if lining {
            pen(.shadow, 1.02)
            place(offset) {
                context.addPath(edge)
                context.strokePath()
            }
        }
        context.addPath(edge)
        for p in border { lineTo(p) }
        fill(silk)
        context.fillPath()
        return edge
    }

    // When a clasp occupies either end, leave both anchors free.
    func beads(
        _ start: CGPoint, _ bend: CGPoint, _ end: CGPoint, divisions: Int,
        includeEnds: Bool = false, _ draw: (Int, CGPoint) -> Void
    ) {
        let inset = includeEnds ? 0 : 1
        for i in inset...(divisions - inset) {
            draw(i, quadratic(start, bend, end, Double(i) / Double(divisions)))
        }
    }

    func crystal(_ x: Double, _ y: Double, _ r: Double, _ h: Double, _ c: Ink = .orchid) {
        let a = pt(x, y - h)
        let b = pt(x + r, y)
        let d = pt(x, y + h)
        let e = pt(x - r, y)
        let z = pt(x - 0.19 * r, y + h * 0.28)

        polygon([a, b, d, e], c)
        polygon([a, e, z], .glint)
        polygon([z, b, d], .violet)
        polygon([a, z, b], .lilac)
        strip([a, b, d, e, a], max(0.51, r * 0.15), .lead)
    }

    // The worn clasp has six interlaced ribbons and one enamel centre.
    // This is distinct from the nested seven-petal design on the prop sheet.
    func clasp(_ x: Double, _ y: Double, _ radius: Double, _ angle: Double = 0) {
        place(x, y, angle, radius / 152) {
            context.setLineJoin(.round)
            context.setLineCap(.round)
            disc(0, 0, 115, .lead)
            disc(0, 0, 108, .shadow)
            let border = radius > 22 ? 5.1 : 8.0

            // The two ends adjacent to the seam each pass over the
            // preceding ribbon. Clip without antialiasing inside solid ink.
            for side in 0..<8 {
                place(0, 0, tau * Double(side % 6) / 6) {
                    if side >= 6 {
                        context.setShouldAntialias(false)
                        context.clip(to: side == 6 ? box(-119, -167, 109, 205) : box(-114, -29, 85, 65))
                        context.setShouldAntialias(true)
                    }
                    let ribbon = {
                        self.cubicTo(-78, -65, -62, -123, -27, -131)
                        self.cubicTo(8, -141, 45, -115, 47, -76)
                    }
                    path(.lead, 41 + 2 * border, -55, -2, ribbon)
                    path(.periwinkle, 41, -55, -2, ribbon)
                    path(.ice, 31, -58, -4, ribbon)
                    path(.silk, 8, -48, -7) { quadTo(-72, -94, -25, -122) }
                    path(.glint, 6.3, -68, -51) { quadTo(-67, -118, -29, -135) }
                }
            }
            disc(0, 0, 36, .lead)
            disc(0, 0, 31, .periwinkle)
            place(0, 0, -0.21) {
                inked(.ice, .silk, 1.9, -27, -9) {
                    quadTo(-23, -26, -4, -28)
                    lineTo(14, -29)
                    quadTo(23, -23, 24, -8)
                    lineTo(19, 8)
                    lineTo(4, 19)
                    quadTo(-16, 23, -25, 11)
                }
                oval(-9, -17, 11, 8, .glint)
            }
        }
    }

    // Diamond, loose link, second diamond, a long silk brush and a small
    // side fringe. The last two swing about separate attachment points.
    func templeDrop(_ tilt: Double, _ p: Pose) {
        place(0, 0, tilt) {
            for y in [3.0, 10, 35, 43, 74] {
                ring(0, y, 4.2, 2.01, .lead)
                ring(-0.44, y - 0.5, 3.8, 0.91, .ice)
            }
            crystal(0, 22, 6.6, 10.1, .silk)
            crystal(0, 56, 9.2, 14.8, .ice)
            place(0, 78, -0.053 - 0.045 * p.sway) {
                inked(.periwinkle, .lead, 1.43, 1, 0) {
                    quadTo(11, 14, 13, 26)
                    quadTo(16, 43, 21, 48)
                    lineTo(11, 56)
                    quadTo(7, 24, -2, 7)
                }
                path(.ice, 2.4, 5, 13) { quadTo(10, 38, 16, 49) }
                crystal(16, 51, 4.1, 6.2, .silk)
            }
            place(0, 78, 0.42 * p.swing) {
                inked(.silk, .lead, 1.75, -4, 1) {
                    quadTo(-8, 53, -10, 67)
                    quadTo(0, 72, 10, 67)
                    quadTo(7, 53, 4, 1)
                }
                shape(.shadow, 1, 12) {
                    lineTo(4, 12)
                    lineTo(9, 66)
                    lineTo(6, 68)
                }
                shape(.ice, -3, 10) {
                    lineTo(-2, 11)
                    lineTo(-1, 68)
                    lineTo(-6, 66)
                }
                path(.periwinkle, 1.6, 1, 14) { lineTo(2, 68) }
                for j in -3...3 {
                    let x = Double(j) * 2.66
                    let y = 68.6 - Double(j * j) * 0.21
                    line(pt(x, y), pt(x, y + Double(abs(j % 2)) + 0.67), 1.24, .lead)
                }
                inked(.periwinkle, .lead, 1.88, -5, 9) {
                    quadTo(-7, -6, 0, -4)
                    quadTo(7, -6, 5, 9)
                    lineTo(-5, 9)
                }
                oval(-2, 2, 2, 3.8, .glint)
                line(pt(-6, 7.6), pt(6, 7.6), 2, .lead)
            }
        }
    }

    func pendant(_ x: Double, _ y: Double, _ k: Double, _ swing: Double) {
        place(x, y, swing, k) {
            line(.zero, pt(0, 13), 2, .lead)
            for i in 0...2 {
                let a = 6.4 * Double(i) + 4.7
                ring(0, a, 3, 1.3, .lead)
                ring(-0.35, a - 0.3, 2.6, 0.65, .ice)
            }
            crystal(0, 27, 5.2, 9)
            ring(0, 39, 3.4, 1.5, .lead)
            place(0, 40, 0.61 * swing) {
                inked(.periwinkle, .lead, 1.1, -2, 1) {
                    lineTo(2, 1)
                    quadTo(5, 19, 6.2, 37)
                    quadTo(-0.7, 41, -6.2, 37)
                }
                shape(.ice, -1, 7) {
                    lineTo(1, 5)
                    lineTo(1.7, 37)
                    lineTo(-3.4, 37)
                }
                line(pt(2, 13), pt(3.9, 37), 0.87, .shadow)
                rect(-4.4, 0, 8.8, 5, .lead)
                rect(-3.6, 1, 4.3, 2, .ice)
                for i in -2...2 {
                    line(pt(2.1 * Double(i), 38), pt(2.3 * Double(i), 39 + Double(abs(i) % 2)), 0.88, .lead)
                }
            }
        }
    }

    func horn() {
        // Horn base at the origin. Its ridges narrow towards the tip.
        let a: Ink = .silk
        let b: Ink = .periwinkle
        let c: Ink = .shadow
        let d: Ink = .ice
        let profile = {
            self.quadTo(-43, -45, -41, -62)
            self.quadTo(-4, -99, -7, -124)
            self.quadTo(-2, -127, -5, -135)
            self.quadTo(-3, -153, 7, -165)
            self.quadTo(6, -172, 11, -174)
            self.quadTo(29, -212, 68, -227)
            self.quadTo(34, -188, 40, -151)
            self.quadTo(43, -145, 40, -143)
            self.quadTo(40, -128, 45, -112)
            self.quadTo(49, -106, 46, -102)
            self.quadTo(43, -78, 47, -69)
            self.quadTo(51, -62, 45, -57)
            self.quadTo(45, -32, 21, -9)
            self.quadTo(0, 8, -22, 5)
        }
        inked(a, .plum, 2.2, -22, 5, profile)
        stencil(-22, 5, profile) {
            shape(b, 67, -225) {
                quadTo(9, -161, 18, -103)
                quadTo(22, -36, -38, -21)
                lineTo(3, 26)
                lineTo(120, -22)
            }
            shape(c, 45, -114) {
                quadTo(32, -53, 12, -26)
                lineTo(51, -13)
            }
            shape(d, -32, -65) {
                quadTo(4, -92, 5, -144)
                quadTo(12, -195, 53, -215)
                quadTo(15, -175, 12, -124)
                quadTo(9, -76, -8, -43)
            }
            let bands = [
                (-37.0, -66.0, 46.0, -53.0), (-18, -91, 45, -82), (-7, -122, 46, -106), (-4, -143, 41, -138),
                (4, -165, 39, -158), (16, -188, 45, -184), (29, -205, 53, -202),
            ]
            for (i, row) in bands.enumerated() {
                let (x, y, r, s) = row
                let bend = 11.9 - 1.46 * Double(i)
                let w = 2.3 - Double(i) * 0.21
                let m = mix(x, r, i.isMultiple(of: 2) ? 0.45 : 0.57)
                let edge = 0.4 * (y - s) + s + 2
                path(c.alpha(0.84), w * 0.73, x - 3, y - 2.4) {
                    quadTo(x + 8, y + bend, m, edge)
                    quadTo(m + 7, s + bend * 0.44, r + 1, s - 3)
                }
                path(d, w, x, y) {
                    quadTo(x + 9, y + bend + 2, m, edge + 1.8)
                    quadTo(m + 8, s + bend * 0.44 + 2, r + 1, s)
                }
                path(c.alpha(0.56), w * 0.49, m, edge) { quadTo(m + 2, edge - 5, m, edge - 8 - bend) }
                shape(d.alpha(0.87), m, edge) {
                    lineTo(m + 3, edge - 0.55 * bend)
                    lineTo(m + 8, edge + 1)
                }
            }
            path(d, 2.6, 16, -27) { quadTo(38, -50, 38, -86) }
            path(c, 1.4, 30, -108) { quadTo(18, -168, 56, -208) }
        }
    }

    func flower(_ x: Double, _ y: Double, _ radius: Double) {
        place(x, y, 0, radius) {
            for i in 0...4 {
                place(0, 0, tau * Double(i) / 5) {
                    inked(.silk, .plum, 0.117, 0, 0) {
                        cubicTo(-1, -0.88, 0.53, -1.71, 0.49, -0.62)
                        quadTo(0.38, -0.17, 0, 0)
                    }
                }
            }
            ring(0, 0, 0.252, 0.088, .dusky)
            disc(0, 0, 0.202, .ice)
        }
    }
}
