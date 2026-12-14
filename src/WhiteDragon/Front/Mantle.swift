import CoreGraphics

extension Canvas {
    // Dorsal wing. The two phalanges rotate about the elbow and the carpal
    // joint. A delayed outer panel reverses after the leading spar.
    func mantle(_ p: Pose, _ side: Double, motion: ((Double) -> Double)? = nil) {
        func lift(_ delay: Double) -> Double {
            0.64 * tanh(1.42 * (motion?(delay) ?? p.wings))
        }
        let beat = lift(0)
        let ripple = 0.71 * p.sway * side + 0.51 * cos(p.time * 4.71 + 0.18 * side)
        let roll = 0.14 * p.turn * side
        let root = pt(63, 355 + roll * 42)
        let elbow = root + dir(0.196 - 0.46 * beat + roll) * 85
        let joint = elbow + dir(-1.074 - 0.36 * lift(0.076) + 0.64 * roll) * 108
        let second = 0.51 - 0.69 * lift(0.164) + 0.057 * ripple + roll
        let tip = joint + pt(207, 260).rotated(second - 0.51) + pt(0, 6 * ripple)
        let carpal = joint + dir(second) * 77
        let hook = joint + dir(second - 3.08) * 51
        let base = elbow + pt(-6, 77 + 8 * ripple)
        let ribs = [
            base, base.to(tip, 0.23) + pt(0, 2 + 15 * beat),
            base.to(tip, 0.49) + pt(0, 4 + 23 * beat),
            base.to(tip, 0.741) + pt(0, -12 + 18 * beat), tip,
        ]
        let upper = {
            self.lineTo(elbow)
            self.quadTo(elbow.to(joint, 0.51) + pt(22, 11), joint)
            self.lineTo(carpal)
        }
        let c1 = carpal + dir(second + 0.12) * 102
        let c2 = tip - dir(second + 1.19) * 121
        let outline = {
            upper()
            self.cubicTo(c1, c2, tip)
        }
        let web = {
            outline()
            self.membrane(ribs) { k, a, b in
                let v = a - b
                let sag = 0.996 + 0.074 * sin(p.time * 4.41 + Double(k))
                return a.to(b, 0.53) + pt(v.y, -abs(v.x)) * sag
            }
            self.quadTo(elbow + pt(-17, 22), root + pt(-7, 71))
        }
        inked(.periwinkle, .plum, 1.88, root.x, root.y, web)
        stencil(
            root.x, root.y, web,
            {
                gradient(.shadow, .periwinkle, joint, elbow + pt(35, 61))
                for j in 0..<4 {
                    let a = ribs[j]
                    let b = ribs[j + 1]
                    let start = (j == 0 ? elbow : joint + dir(second) * (Double(j) * 3.3))
                    let c = start.to(a, 0.47) + pt(19 * Double(j) - 12, -13)
                    let mid = a.to(b, 0.5)

                    shape(.shadow.alpha(0.71), start) {
                        self.cubicTo(start.to(a, 0.4), a.to(start, 0.34), a)
                        quadTo(mid.to(start, 0.91) + pt(23, 28), b)
                        quadTo(mid.to(start, 0.41) + pt(3, -9), start)
                    }
                    shape(.pearl.alpha(0.38), a) {
                        quadTo(mid.to(start, 0.59) + pt(23, 19), b)
                        lineTo(mid)
                        lineTo(a)
                    }
                    path(.dusky.alpha(0.7), 9, start.x, start.y) {
                        quadTo(c.x + 9, c.y, a.x, a.y)
                    }
                    wingRib(start, c, a, rim: (.shadow, 7.5), bone: (.silk, 4.8), highlight: (.ice, 1.72))
                }
            })
        context.setLineJoin(.round)
        for (ink, w) in [(Ink.lead, 15.1), (Ink.periwinkle, 11.6), (Ink.silk, 7.3)] {
            path(ink, w, root.x, root.y, upper)
        }

        // The far spar narrows all the way to a point. The articulated
        // wrist retains a thicker contour than the membrane beneath it.
        let padding = pt(-sin(second), cos(second))
        inked(.silk, .lead, 1.67, carpal - padding * 7.4) {
            cubicTo(c1 - padding * 6.4, c2 - padding * 3.2, tip)
            cubicTo(c2 + padding * 3.2, c1 + padding * 6.4, carpal + padding * 7.4)
        }
        shape(.periwinkle, carpal) {
            cubicTo(c1, c2, tip)
            cubicTo(c2 + padding * 2.4, c1 + padding * 6.1, carpal + padding * 6.5)
        }
        path(.ice, 2.4, root.x, root.y - 2) {
            lineTo(elbow.x, elbow.y - 3)
            quadTo(elbow.x + 42, elbow.y - 21, joint.x, joint.y - 4)
        }
        for j in [2, 6] {
            let u = Double(j) / 7
            let c = joint.to(carpal, u)
            place(c, second, 1.2 - u * 0.59) {
                inked(.periwinkle, .shadow, 1.05, -7, -10) {
                    lineTo(4, -8)
                    lineTo(9, 2)
                    lineTo(5, 9)
                    lineTo(-7, 8)
                    lineTo(-3, 0)
                }
                polygon([pt(-4, -8), pt(4, -7), pt(7, 0), pt(-2, 3)], .ice)
            }
        }

        for v in [elbow, joint] {
            disc(v, 13.7, .shadow)
            crystal(v.x, v.y, 13.5, 13, .pearl)
            disc(v.x - 4, v.y - 4, 3.4, .glint)
        }
        inked(.ice, .plum, 1.34, joint.x - 12, joint.y + 3) {
            quadTo(joint.x - 21, joint.y - 19, hook.x, hook.y)
            quadTo(joint.x - 17, joint.y - 37, joint.x + 9, joint.y - 9)
        }
        path(.periwinkle, 3, joint.x - 8, joint.y - 2) { lineTo(joint.x - 9, joint.y - 13) }
    }
}
