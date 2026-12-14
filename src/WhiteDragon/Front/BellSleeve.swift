import CoreGraphics

extension Canvas {
    // Two lines of ruffles. Every scallop shares its endpoints with the
    // next, so the underside stays attached when the fan opens.
    func flounce(_ p: Pose, _ side: Double, _ arm: FrontArm) {
        let u = 33 * side * p.sway + 27 * side * p.air
        let v = 21 * side * p.curl + 16 * side * p.air
        let trailing = p.reach + p.clothLag
        let wind = 91 * trailing + 102 * p.drift
        let start = arm.elbow
        let end = pt(260 + u + wind, 897 - 71 * p.drift + 12 * p.sway - 84 * trailing)
        let tail = pt(
            167 + 0.52 * u + wind * 0.86, 1058 - 131 * p.drift - 112 * trailing + 14 * p.curl)
        let middle = pt(187 + 0.49 * v + 0.67 * wind, 697 - 54 * trailing)
        let outer = {
            self.quadTo(start.x + 55, start.y - 29, start.x + 59, start.y + 33)
            self.quadTo(middle.x - 12, middle.y - 132, middle.x + 10, middle.y - 18)
            self.quadTo(middle.x + 6, middle.y - 2, end.x, end.y)
            self.quadTo(end.x - 4, end.y + 12, end.x - 28, end.y + 19)
            self.quadTo(end.x - 10, end.y + 28, end.x - 28, end.y + 41)
            self.quadTo(end.x - 45, end.y + 53, end.x - 36, end.y + 63)
            self.quadTo(end.x - 74, end.y + 76, end.x - 71, end.y + 99)
            self.quadTo(tail.x + 33, tail.y + 24, tail.x - 27, tail.y + 19)
            self.quadTo(tail.x - 61, tail.y - 12, middle.x - 64, middle.y + 67)
            self.quadTo(start.x - 11, start.y + 89, start.x - 27, start.y + 23)
        }
        inked(.silk, .plum, 1.12, start.x - 17, start.y - 33, outer)
        stencil(start.x - 17, start.y - 33, outer) {
            gradient(.shadow, .silk, start + pt(21, 86), middle)
            shape(.periwinkle, start.x + 26, start.y) {
                quadTo(middle.x + 19, middle.y - 57, end.x - 42, end.y - 3)
                lineTo(end.x - 17, end.y + 52)
                lineTo(tail.x + 23, tail.y + 6)
                lineTo(middle.x - 31, middle.y)
            }
            shape(.ice, start.x + 48, start.y + 50) {
                quadTo(middle.x + 34, middle.y, end.x - 3, end.y - 19)
                lineTo(end.x - 29, end.y - 27)
                lineTo(end.x - 41, end.y - 14)
            }
            inked(.periwinkle, .shadow, 1.12, end.x + 4, end.y + 1) {
                quadTo(end.x - 72, end.y - 23, end.x - 125, end.y + 62)
                lineTo(end.x - 123, end.y + 101)
                lineTo(tail.x - 103, tail.y + 76)
                lineTo(end.x + 37, end.y + 132)
            }
            shape(.shadow.alpha(0.58), end.x - 62, end.y + 10) {
                quadTo(end.x - 55, end.y + 27, end.x - 87, end.y + 53)
                quadTo(end.x - 51, end.y + 47, end.x - 31, end.y + 41)
                quadTo(end.x - 51, end.y + 39, end.x - 62, end.y + 10)
            }
            path(.silk, 1.39, end.x - 61, end.y + 18) {
                quadTo(end.x - 52, end.y + 46, end.x - 25, end.y + 39)
            }
            path(.lead, 1.18, end.x - 77, end.y + 46) {
                quadTo(end.x - 54, end.y + 67, end.x - 9, end.y + 40)
            }
            path(.lead, 0.97, end.x - 93, end.y + 83) {
                quadTo(end.x - 51, end.y + 65, end.x - 41, end.y + 74)
            }
            path(.shadow, 1.88, end.x - 111, end.y + 35) {
                quadTo(end.x - 69, end.y - 42, end.x + 6, end.y - 22)
            }
            let a = end - pt(46, 54)
            embroideredRose(a.x, a.y, 17)
            path(.ice, 3, middle.x + 5, middle.y - 95) { lineTo(end.x - 65, end.y - 107) }
        }

        let begin = start + pt(20, 8)
        let edge = tail + pt(-20, 14)
        for sign in [1.0, -1] {
            let length = sign > 0 ? 0.73 : 1
            let n = sign > 0 ? 9 : 12
            let spread = sign * 23
            var a = begin + pt(spread, sign * 2)
            var sections = [(CGPoint, CGPoint, CGPoint)]()

            for j in 0..<n {
                let t = Double(j + 1) / Double(n)
                let s = t * length
                let even = j % 2 == 0
                let drift = sin(t * 6.1 - 2.31 * p.time + side) * p.air
                let x = (43 + 8 * abs(drift)) * (even ? 1 : -1)
                let b =
                    quadratic(begin, pt(middle.x - 13, middle.y - 21), edge, s) + pt(spread + 16 * drift, 0)
                let c = a.to(b, even ? 0.87 : 0.9) + pt(x * 0.742, 0)
                sections.append((a, c, b))
                a = b
            }

            let hem = ruffle(
                sections, offset: pt(-13, -3),
                border: [
                    edge.to(tail, 0.67) + pt(-13, -(1 - length) * 617), middle - pt(42, 7), begin - pt(19, 4),
                ],
                silk: sign > 0 ? .silk : .ice, lining: true)
            for (j, (a, b, c)) in sections.enumerated() {
                shape(j % 2 == 0 ? .periwinkle : .shadow.alpha(0.49), a.x, a.y) {
                    quadTo(b, c)
                    quadTo(b + pt(22, 24), a + pt(8, 3))
                }
                path(.ice, 1.36, a.x + 2.3, a.y) { quadTo(b + pt(4, 0), c + pt(2, 0)) }
            }
            pen(.lead, 1.16)
            context.addPath(hem)
            context.strokePath()
            path(.lead, 1.18, a) { quadTo(a.x - 13, a.y + 9, a.x - 27, a.y + 3) }
        }
    }

    // The top edge is fastened at the elbow. The wave reaches the fold,
    // then the free end, which reverses last and shows its lining.
    func liftedSleeve(_ p: Pose, _ arm: FrontArm, _ side: Double) {
        let left = side > 0
        let free = p.unfolding
        let stroke = free + 0.62 * p.clothLag
        let phase = p.time * 3.31 - 0.75 * side
        let roll = (left ? 0.635 - 0.342 * stroke : 0.674 - 0.188 * stroke) + 0.09 * sin(phase)

        func at(_ x: Double, _ y: Double) -> CGPoint {
            let lift = ease(8, 376, x)
            let flutter = sin(phase - 0.0084 * x - 0.0012 * y)
            let wave = (16 * lift + 0.097 * y) * (0.68 + 0.39 * p.air)
            let spread = 0.74 + 0.113 * free + (left ? -0.13 * free : 0.097) + 0.084 * p.drift
            let dx = x * spread + wave * (0.51 + 0.31 * cos(phase - 0.006 * y))
            let dy =
                y * 0.911 + wave * flutter + 47 * lift * sin(phase - 1.91) + (left ? 37 * lift * free : 0)
            return arm.elbow + pt(dx, dy).rotated(roll)
        }

        let start = at(-54, 4)
        let lining = {
            self.quadTo(at(3, -40), at(55, -17))
            self.cubicTo(at(116, 31), at(66, 88), at(157, 102))
            self.cubicTo(at(240, 108), at(250, 44), at(311, 95))
            self.quadTo(at(354, 129), at(302, 177))
            self.cubicTo(at(259, 233), at(347, 186), at(393, 244))
            self.quadTo(at(404, 309), at(308, 349))
            self.cubicTo(at(377, 234), at(256, 194), at(205, 243))
            self.cubicTo(at(189, 183), at(108, 238), at(81, 144))
            self.quadTo(at(15, 132), start)
        }
        inked(.periwinkle, .plum, 1.39, start, lining)
        stencil(start, lining) {
            shape(.shadow, at(36, -4)) {
                quadTo(at(73, 213), at(169, 104))
                quadTo(at(128, 119), at(109, 11))
            }
            shape(.shadow, at(277, 84)) {
                cubicTo(at(350, 90), at(257, 161), at(287, 179))
                quadTo(at(203, 194), at(277, 84))
            }
            shape(.shadow, at(221, 161)) {
                quadTo(at(244, 228), at(306, 266))
                quadTo(at(343, 247), at(357, 334))
                lineTo(at(151, 345))
            }
        }

        let hem = {
            self.quadTo(at(104, -16), at(109, 61))
            self.cubicTo(at(116, 153), at(210, 76), at(262, 82))
            self.quadTo(at(311, 81), at(319, 112))
            self.cubicTo(at(279, 69), at(261, 151), at(268, 169))
            self.cubicTo(at(330, 144), at(399, 170), at(400, 251))
            self.cubicTo(at(373, 211), at(312, 229), at(267, 256))
            self.cubicTo(at(249, 209), at(247, 157), at(204, 143))
            self.cubicTo(at(142, 129), at(149, 202), at(98, 190))
            self.quadTo(at(-6, 151), at(2, 38))
        }

        let crest = at(3, -16)
        inked(.silk, .lead, 1.48, crest, hem)
        stencil(crest, hem) {
            shape(.periwinkle, at(84, -10)) {
                cubicTo(at(98, 88), at(111, 194), at(193, 122))
                quadTo(at(81, 267), at(22, 83))
            }
            shape(.shadow, at(28, -29)) {
                quadTo(at(42, 133), at(118, 164))
                quadTo(at(53, 91), at(99, -33))
            }
            shape(.ice, at(239, 111)) {
                cubicTo(at(315, 119), at(342, 228), at(417, 212))
                cubicTo(at(403, 196), at(311, 100), at(239, 111))
            }
            shape(.periwinkle, at(196, 131)) {
                quadTo(at(274, 127), at(323, 240))
                quadTo(at(282, 230), at(261, 275))
            }
        }
        path(.shadow, 1.31, at(191, 141)) { quadTo(at(221, 140), at(268, 169)) }

        // The front fold twists in the opposite direction.
        let tip = at(-49, 17)
        let fold = {
            self.cubicTo(at(4, 38), at(-12, -12), at(49, 10))
            self.cubicTo(at(31, 73), at(53, 150), at(101, 158))
            self.cubicTo(at(157, 167), at(246, 36), at(305, 153))
            self.cubicTo(at(245, 105), at(172, 248), at(91, 215))
            self.cubicTo(at(37, 195), at(40, 137), at(5, 120))
            self.quadTo(at(-67, 96), tip)
        }
        inked(.ice, .lead, 1.36, tip, fold)
        stencil(tip, fold) {
            shape(.periwinkle, at(38, 5)) {
                quadTo(at(15, 139), at(100, 205))
                quadTo(at(52, 160), at(51, 24))
            }
            shape(.periwinkle, at(78, 152)) {
                cubicTo(at(125, 215), at(222, 49), at(290, 123))
                quadTo(at(192, 128), at(150, 170))
                quadTo(at(114, 205), at(78, 152))
            }
            shape(.shadow, at(-32, 25)) {
                quadTo(at(3, 72), at(37, 149))
                quadTo(at(15, 79), at(15, -2))
            }
        }
    }

    func frontShoulder(_ p: Pose, _ side: Double, _ arm: FrontArm) {
        let a = arm.upper - .pi / 2
        let u = arm.shoulder
        shape(.skin, 33, 278) {
            quadTo(53, 279, 69, 286)
            lineTo(58, 307)
            lineTo(35, 331)
        }
        place(u, a) {
            inked(.skin, .plum, 1.16, -16, -13) {
                quadTo(17, -35, 22, 6)
                lineTo(18, 69)
                lineTo(-18, 68)
                quadTo(-15, 42, -21, 24)
            }
            shape(.flush, 11, -12) {
                quadTo(19, 5, 17, 58)
                lineTo(8, 52)
                lineTo(13, 29)
            }
            shape(.ice, -12, -9) {
                quadTo(-12, 3, -5, 7)
                quadTo(-7, -7, -12, -9)
            }
            inked(.silk, .lead, 1.33, -18, 45) {
                quadTo(0, 43, 17, 54)
                cubicTo(24, 101, 41, 121, 30, 156)
                quadTo(5, 194, -32, 156)
                quadTo(-29, 99, -18, 45)
            }
            shape(.ice, -16, 52) {
                quadTo(-6, 86, 17, 124)
                lineTo(-6, 112)
                lineTo(-22, 136)
            }
            shape(.periwinkle, 17, 61) {
                quadTo(35, 92, 33, 121)
                lineTo(11, 111)
                lineTo(11, 81)
            }
            shape(.periwinkle, -18, 79) {
                lineTo(-14, 121)
                lineTo(-29, 141)
            }
            inked(.periwinkle, .lead, 1.05, -21, 40) {
                quadTo(5, 21, 22, 38)
                lineTo(24, 62)
                quadTo(0, 47, -21, 63)
            }
            shape(.ice, -20, 43) {
                quadTo(2, 26, 20, 42)
                lineTo(20, 49)
                quadTo(0, 37, -19, 55)
            }
            crystal(3, 46, 8, 10, .silk)
            crystal(3, 61, 4.5, 6.6, .pearl)
            place(3, 65, -a) { pendant(0, 0, 0.61, p.swing * side) }
        }
    }

    func forearm(_ p: Pose, _ arm: FrontArm) {
        let d = arm.wrist - arm.elbow
        let angle = arm.lower - .pi / 2
        let k = hypot(d.x, d.y)
        let cuff = arm.offering ? 21 + 16 * arm.roll : 39.0

        place(arm.elbow, angle) {
            let base = pt(-16.4, cuff - 2)
            inked(.skin, .plum, 1.1, base) {
                quadTo(0, cuff - 23, 17.6, cuff - 9)
                cubicTo(18.1, cuff + 21, 9.7, k - 29, 10.3, k + 2)
                lineTo(-10.3, k + 2)
                quadTo(-9.1, k - 36, base.x, base.y)
            }
            shape(.flush, base) {
                quadTo(-11, k - 47, -10, k)
                quadTo(-7, k - 13, -7, k - 29)
                quadTo(-8, cuff, 15, cuff + 2)
            }
            shape(.ice, 10, k - 54) {
                quadTo(14, cuff + 8, 13, k - 39)
                lineTo(10, k - 31)
            }
        }

        // The cut silk turns with the forearm while the free fold hangs
        // under the elbow. The lip overlaps the root of the forearm.
        place(arm.elbow, angle) {
            let lip = {
                self.cubicTo(-35, 16, -22, cuff - 3, -29, cuff + 29)
                self.cubicTo(-19, cuff + 9, -11, cuff - 3, 5, cuff - 2)
                self.quadTo(22, cuff - 1, 30, cuff + 19)
                self.quadTo(30, cuff - 7, 26, 2)
            }
            shape(.silk, -26, -4) {
                lip()
                quadTo(1, -37, -26, -4)
            }
            shape(.ice, -27, 2) {
                quadTo(-9, -4, 24, cuff - 12)
                quadTo(-7, cuff - 18, -28, cuff + 27)
                quadTo(-25, cuff + 4, -27, 2)
            }
            shape(.periwinkle, 25, -3) {
                quadTo(34, cuff - 12, 30, cuff + 13)
                quadTo(24, cuff - 11, -5, cuff - 4)
                quadTo(27, cuff - 17, 25, -3)
            }
            path(.lead, 1.18, -26, -4, lip)
        }
        if arm.offering {
            place(arm.wrist, arm.hand, 1.004) {
                unfurl(arm.roll, p.sway)
            }
        } else {
            place(arm.wrist, arm.hand, 0.791) {
                relaxedHand(p)
            }
        }
    }
}
