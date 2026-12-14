import CoreGraphics

extension Canvas {
    func nearArm(_ p: Pose) {
        let h = p.drift
        let shoulder = p.shoulder
        let elbow = p.elbow
        let wrist = p.wrist
        let angle = p.upperAngle
        let u = 23 * p.sway + 45 * p.air + 96 * h
        let f = 38 * p.curl + 51 * p.air + 165 * h
        let drop = 1 - 0.24 * (p.reach + p.clothLag)
        let spread = ease(0.24, 1.52, p.lowerAngle)
        let bend = ease(1.94, 2.93, p.lowerAngle)
        let lift = ease(0.53, 1.22, angle)
        let forward = dir(.pi / 2 + p.lowerAngle)
        let cross = pt(-forward.y, forward.x)

        // Each side of the mouth lies on the section of the forearm
        // emerging from the sleeve. Its axis turns with the elbow.
        let opening = 18 + 11 * spread + 22 * lift - 10 * bend
        let pocket = elbow + forward * opening
        let lip = pocket + cross * 20
        let bottom = opening - (1 + 7 * spread + 13 * lift - 5 * bend)
        let under = elbow + forward * bottom - cross * 20
        let crease = (lip + under) * 0.5 - forward * (9 + 5 * spread - 6 * bend)
        let rear = elbow + pt(31 + 12 * lift, 44)
        let front = elbow + pt(9 - 34 * lift - 22 * bend, 90 + 23 * p.clothLag)
        let drift = -133 * p.clothLag

        // The lining recedes behind the wrist.
        let insideLip = under - cross * 5 + forward * 5
        let hollow = insideLip + pt(-11 - 16 * spread, 35)
        inked(.periwinkle, .lead, 1.26, insideLip) {
            quadTo(hollow, front)
            cubicTo(
                front + pt(12, 175), elbow + pt(27, 263), elbow + pt(u + drift + 0.28 * f + 72, 491 * drop))
            quadTo(elbow + pt(0.53 * u + 46, 246), rear)
            quadTo(elbow + pt(16, 1), lip)
            lineTo(under)
        }
        shape(.shadow, under) {
            quadTo(hollow + pt(13, -4), front)
            lineTo(rear)
            quadTo(elbow + pt(16, 1), lip)
        }

        func arm(_ x: Double, _ y: Double) -> CGPoint { shoulder + pt(x, y).rotated(angle) }
        place(shoulder, angle) {
            inked(.skin, .plum, 1.45, -30, 2) {
                cubicTo(-26, -38, 24, -43, 31, 0)
                quadTo(34, 22, 26, 55)
                lineTo(-24, 55)
                quadTo(-24, 35, -30, 2)
            }
            shape(.flush, 12, -24) {
                quadTo(38, -7, 27, 47)
                lineTo(15, 39)
                quadTo(30, 7, 12, -24)
            }
            shape(.ice, -11, -18) {
                quadTo(-20, -10, -18, 0)
                quadTo(-13, -5, -11, -18)
            }
        }

        // The two sides curve away from the binding. A single highlight
        // follows the fold that carries the weight of the hanging silk.
        let outside = arm(-26, 57)
        let inside = arm(27, 56)
        let turn = lip + pt(6, -23).to(pt(23 - 32 * bend, 3 - 16 * bend), spread)
        let arc = arm(-27, 129).to(turn + pt(42 + 16 * lift, 9 * lift), spread * (1 - bend))
        let panel = {
            self.cubicTo(arm(-31, 89), arc, turn)
            self.quadTo(lip + pt(4, -5), lip)
            self.quadTo(lip + pt(27, 31), front)
            self.quadTo(elbow + pt(32, 61), rear)
            self.cubicTo(arm(44, 146), arm(30, 88), inside)
        }
        inked(.silk, .lead, 1.27, outside, panel)
        stencil(outside, panel) {
            shape(.periwinkle, outside) {
                quadTo(arm(-14, 95), turn + pt(29, 11))
                quadTo(turn + pt(34, 5), outside)
            }
            let tuck = arm(15, 88)
            shape(.periwinkle, tuck) {
                quadTo(arm(17, 162), turn)
                cubicTo(turn + pt(29, 46), arm(16, 135), tuck)
            }
            shape(.periwinkle, inside) {
                cubicTo(arm(18, 126), elbow + pt(5, 53), lip + pt(23, 13))
                lineTo(front)
                lineTo(rear + pt(28, 12))
                lineTo(arm(52, 95))
            }
            shape(.shadow, lip + pt(25, 25)) {
                quadTo(elbow + pt(18, 60), arm(31, 121))
                quadTo(rear + pt(4, 1), front)
            }
            shape(.ice, arm(-11, 66)) {
                quadTo(arm(4, 98), turn + pt(21, 13))
                quadTo(arm(-13, 109), arm(-11, 66))
            }
        }
        place(shoulder, angle) {
            inked(.silk, .plum, 1.18, -29, 41) {
                quadTo(1, 19, 32, 39)
                quadTo(29, 53, 31, 71)
                quadTo(2, 52, -30, 74)
                quadTo(-26, 58, -29, 41)
            }
            shape(.periwinkle, 14, 33) {
                quadTo(23, 51, 15, 63)
                quadTo(23, 65, 30, 70)
                quadTo(28, 54, 31, 39)
            }
            path(.shadow, 1.31, -28, 46) { quadTo(1, 24, 31, 44) }
            path(.shadow, 1.24, -29, 69) { quadTo(1, 47, 30, 66) }
            crystal(0, 66, 7, 10)
            clasp(0, 46, 13.1)
            place(0, 72, -angle) { pendant(0, 0, 0.745, p.swing) }
        }

        let n = 8
        for side in [1.0, -1] {
            var previous = side > 0 ? rear : front
            var folds = [(CGPoint, CGPoint, CGPoint)]()
            for i in 0...n {
                let k = Double(i) / Double(n)
                let z = Double(i)
                let width = side * (35 + 8 * p.curl)
                let v = sin(z * 2.42 + p.time * 3 + side)
                let end =
                    elbow
                    + pt(
                        57 + side * 25 + (u + drift) * k * k + f * k * 0.37 + 12 * v + width
                            * (i % 2 == 0 ? -0.23 : 0.27),
                        122 + (552 - 67 * side) * k * drop + 9 * v)
                let control = previous.to(end, 0.44) + pt(width * (i % 2 == 0 ? 1.44 : -1.26), 0)
                folds.append((previous, control, end))
                previous = end
            }

            let hem = ruffle(
                folds, offset: pt(20 * side, 3),
                border: [elbow + pt(60 + u + drift + f * 0.38, 682 * drop - 33 * side), elbow + pt(14, 54)],
                silk: side > 0 ? .silk : .ice)
            for (i, fold) in folds.enumerated() {
                let (a, b, c) = fold
                if i % 2 == 0 {
                    shape(.periwinkle, a) {
                        quadTo(b, c)
                        lineTo(c + pt(18 * side, 33))
                    }
                }
            }
            pen(.lead, 1.46)
            context.addPath(hem)
            context.strokePath()
        }

        // The leading edge rolls over, then drops vertically. Its join
        // to the first ruffle stays inside the arc of the cuff.
        let top = lip + pt(18 - 13 * bend, 2 - 3 * bend)
        let corner = front + pt(44, -9)
        inked(.ice, .lead, 1.15, lip) {
            quadTo(lip + pt(9 - 18 * bend, -7), top)
            cubicTo(top + pt(26, 14), corner - pt(18, 66), corner + pt(17, 18))
            quadTo(front + pt(21, -29), front)
            cubicTo(front + pt(-14 * lift, -38), (under + pt(4, 31)).to(under, bend), under)
            quadTo(crease, lip)
        }
        shape(.periwinkle, top) {
            cubicTo(top + pt(14, 29), front + pt(3, -23), front)
            quadTo(front + pt(41, -34), corner)
            quadTo(top + pt(14, 29), top)
        }
        path(.shadow, 1.01, lip + pt(6, -1)) {
            quadTo(top + pt(11, 18), front + pt(37, -24))
        }

        // Draw the skin up to the same two ends of the silk. Turning
        // to the glass puts the hand and forearm in front of the binding.
        func along(_ x: Double, _ y: Double) -> CGPoint { elbow + forward * x + cross * y }
        inked(.skin, .plum, 1.27, under) {
            cubicTo(along(bottom + 27, -21), along(83, -13), along(119, -12))
            quadTo(along(141, -10), along(155, -12))
            lineTo(along(155, 12))
            cubicTo(along(101, 11), along(opening + 17, 21), lip)
            quadTo(crease, under)
        }
        shape(.flush, under + cross) {
            cubicTo(along(bottom + 26, -19), along(90, -12), along(151, -10))
            quadTo(along(99, -5), quadratic(under, crease, lip, 0.29))
        }
        shape(.ice.alpha(0.74), along(58, 10)) {
            quadTo(along(88, 6), along(114, 7))
            quadTo(along(78, 10), along(58, 10))
        }
        profileHand(p, at: wrist)
    }
}
