import Darwin

extension Canvas {
    // Coordinates are on the side view. The wing bends at the wrist,
    // then each rib lags further behind the body on both half-strokes.
    func dragonWing(_ pose: Pose, far: Bool = false) {
        let f = pose.wings
        let h = pose.time * 4.7
        let lift = 113 * f + 14 * pose.curl + 3 * cos(h) + (far ? -19 : 0)
        let roll = 0.13 * f
        let phase = pose.sway * 0.75
        let wrist = pt(480 + 29 * f + phase * 8, 239 - lift)
        let outer = pt(549 + 31 * f, 281 - 0.81 * lift)
        let thumb = wrist + pt(-42, -21 - 9 * f)
        let inner = pose.rib(0.25)
        let middle = pose.rib(0.5)
        let last = pose.rib(0.75)
        let tip = pose.rib(1)
        let edge = pt(631 + 152 * tip + 23 * phase, 658 - 244 * tip + 42 * phase)
        let ribs = [
            pt(423, 495 - 63 * f), pt(457 + 27 * inner, 487 - 117 * inner),
            pt(511 + 69 * middle + 12 * phase, 515 - 129 * middle + 17 * phase),
            pt(581 + 97 * last + 16 * phase, 534 - 155 * last + 29 * phase), edge,
        ]
        let x = [388.0, 466, 529, 613]
        let shadow = Ink.dusky.to(.lead, far ? 0.6 : 0)
        let bone = Ink.silk.to(.shadow, far ? 0.73 : 0)
        let skin = Ink.periwinkle.to(.dusky, far ? 0.6 : 0)
        let lip = Ink.ice.to(.periwinkle, far ? 0.8 : 0)
        let shift = dir(-0.73 - roll) * 36
        let root = pt(348, 352)
        let hook = wrist + pt(19, 7)
        let membranes = {
            self.quadTo(pt(495, 454 - 0.67 * lift), wrist)
            self.lineTo(outer)
            self.cubicTo(outer + pt(79 + 58 * f, 77 - 46 * f), edge + pt(63 + 42 * f, -136), edge)
            self.membrane(ribs) { i, a, b in
                let v = a.to(b, 0.5)
                let sag = [55.0, 76, 86, 132][i] * (1 + 0.056 * phase)
                return pt(v.x + (i == 3 ? 27 : 4), min(a.y, b.y) - sag)
            }
            self.lineTo(root)
        }
        inked(skin, .plum, 1.84, root.x, root.y, membranes)
        stencil(root, membranes) {
            gradient(shadow, skin, pt(474, 292 - lift), pt(545, 499 - lift * 0.82))
            let pulse = positionOfPulse(pose, far)
            for i in 0..<4 {
                let u = ribs[i]
                let v = ribs[i + 1]
                let anchor = wrist + pt(12 * Double(i), 7 * Double(i))
                shape(shadow.alpha(0.83), anchor.x, anchor.y) {
                    lineTo(u)
                    quadTo(pt(x[i] + 62 * f, 436 - 115 * f + phase * 13), anchor + shift * 0.08)
                }
                let mid = u.to(v, 0.59)
                let a = mid.to(anchor, i == 3 ? 0.52 : 0.49)
                let b = mid.to(anchor, i == 3 ? 0.44 : 0.39)
                polygon([u, a, v, b], bone.alpha(0.23))
                shape(bone.alpha(0.54), u.x, u.y) {
                    lineTo(mid - pt(5, 63))
                    lineTo(v)
                    lineTo(mid)
                }
                if i < 3 {
                    let foot = ribs[i + 1]
                    let dst = pt(x[i + 1] + f * (24 + 31 * Double(i)), 378 - 131 * f + 24 * phase)
                    wingRib(
                        anchor, dst, foot, rim: (shadow, 7.3), bone: (bone, 4.8), highlight: (lip, 1.4),
                        pulse: sat(pulse * 4 - Double(i)))
                }
            }
        }

        // A pale, tapered radius passes through the articulated wrist.
        let base = pt(424, 378 + phase * 8)
        inked(bone, .lead, 1.73, 340, 330) {
            quadTo(pt(453, 436), wrist + pt(-7, 9))
            lineTo(hook)
            quadTo(491 + 27 * f, 409 - 0.56 * lift, base.x, base.y + 20)
            lineTo(349, 383)
        }
        path(lip, 5.5, 344, 342) { quadTo(pt(454, 442), wrist + pt(3, 13)) }
        path(shadow, 3.5, 348, 359) { quadTo(pt(463, 459), wrist + pt(10, 18)) }
        for i in 0..<5 {
            let k = Double(i) * 0.153 + 0.17
            let loc = quadratic(root + pt(0, 9), pt(465 + 20 * f, 450 - 0.68 * lift), wrist, k)
            place(loc, 0.45 - k * 1.8) {
                path(shadow, 1.6, -5, -10) {
                    lineTo(1, 0)
                    lineTo(-6, 9)
                }
                path(lip, 2, -2, -10) {
                    lineTo(4, 0)
                    lineTo(-3, 9)
                }
            }
        }
        inked(bone, .lead, 1.5, thumb) {
            quadTo(wrist.x - 11, wrist.y - 33, wrist.x + 4, wrist.y - 12)
            lineTo(outer.x + 9, outer.y - 6)
            cubicTo(
                outer.x + 102 + 69 * f, outer.y + 90 - 44 * f, edge.x + 61 + 49 * f, edge.y - 132, edge.x,
                edge.y)
            cubicTo(
                edge.x + 46 + 30 * f, edge.y - 119, outer.x + 84 + 72 * f, outer.y + 98 - 44 * f, outer.x - 1,
                outer.y + 7)
            lineTo(wrist.x - 7, wrist.y + 4)
            quadTo(wrist.x - 22, wrist.y - 19, thumb.x, thumb.y)
        }
        path(lip, 3.1, wrist.x - 5, wrist.y - 9) {
            lineTo(outer.x + 5, outer.y - 2)
            cubicTo(
                outer.x + 98 + 70 * f, outer.y + 94 - 44 * f, edge.x + 54 + 45 * f, edge.y - 130, edge.x + 4,
                edge.y - 12)
        }
        for i in 0..<5 {
            let k = Double(i) * 0.245
            let p = wrist.to(outer, k)
            place(p, 0.61 + 0.19 * f, 1.11 - 0.52 * k) {
                inked(bone, shadow, 1.23, -7, -10) {
                    quadTo(0, -17, 10, -10)
                    lineTo(5, -1)
                    lineTo(9, 10)
                    quadTo(0, 17, -9, 12)
                    lineTo(-12, 1)
                }
                polygon([pt(-9, 1), pt(0, -11), pt(5, -1), pt(0, 10)], lip)
            }
        }
        place(wrist.x + 3, wrist.y - 4, 0.53 + roll) {
            crystal(0, 0, far ? 6.7 : 8.4, far ? 9.5 : 11.9, .silk)
            disc(-1.6, -2.5, 1.8, .glint)
        }
    }

    private func positionOfPulse(_ p: Pose, _ far: Bool) -> Double {
        sat(p.glow - (far ? 0.14 : 0))
    }
}
