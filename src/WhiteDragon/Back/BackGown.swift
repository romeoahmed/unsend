import CoreGraphics

extension Canvas {
    // The train pools on the floor. Air travels through the two loose
    // borders before catching the lining. Keep the embroidered crests on
    // the folded surface, clear of the heels.
    func longGown(_ p: Pose, _ side: Double) {
        let fan = 15 * p.curl * side + 39 * p.drift * side
        let air = p.air * sin(p.time * 2.71 + side * 0.48)
        let breeze = (52 * air + 39 * p.drift + 54 * p.unfolding) * side
        let fall = (24 * p.sway + 27 * p.drift) * side

        func at(_ x: Double, _ y: Double) -> CGPoint {
            let edge = ease(24, 217, x)
            let wave = mix(fan, breeze, ease(593, 1028, y))
            return pt(
                x + edge * mix(wave, fall, ease(1042, 1301, y)),
                y + (8 * p.curl - 33 * p.unfolding) * edge * bell(538, 691, 1077, 1257, y))
        }
        shape(.dusky, -3, 559) {
            lineTo(85, 594)
            quadTo(91, 1168, 162, 1260)
            cubicTo(114, 1292, 47, 1273, -2, 1273)
        }
        shape(.shadow, 22, 941) {
            quadTo(39, 1191, 16, 1259)
            quadTo(45, 1256, 73, 1264)
            quadTo(46, 1219, 22, 941)
        }
        place(27, 0) { backShoe(p, side) }
        let start = at(-4, 473)
        let train = {
            self.lineTo(at(89, 478))
            self.cubicTo(at(174, 647), at(150, 1017), at(252, 1176))
            self.cubicTo(at(272, 1208), at(314, 1189), at(332, 1220))
            self.cubicTo(at(354, 1245), at(352, 1241), at(324, 1261))
            self.quadTo(at(304, 1292), at(269, 1287))
            self.cubicTo(at(246, 1291), at(240, 1322), at(196, 1302))
            self.cubicTo(at(166, 1300), at(156, 1337), at(111, 1312))
            self.quadTo(at(78, 1297), at(49, 1316))
            self.cubicTo(at(64, 1279), at(60, 1213), at(54, 1178))
            self.quadTo(at(36, 1143), at(-4, 1127))
            self.cubicTo(at(-21, 1063), at(8, 934), start)
        }
        inked(.silk, .lead, 1.56, start, train)
        stencil(start, train) {
            shape(.periwinkle, at(45, 648)) {
                cubicTo(at(42, 973), at(133, 1124), at(49, 1317))
                quadTo(at(97, 1243), at(140, 1230))
                quadTo(at(97, 1167), at(45, 648))
            }
            shape(.ice, at(79, 680)) {
                cubicTo(at(117, 1045), at(114, 1152), at(233, 1244))
                quadTo(at(133, 1242), at(112, 1300))
                cubicTo(at(166, 1188), at(99, 1116), at(79, 680))
            }
            shape(.periwinkle, at(138, 780)) {
                quadTo(at(168, 1116), at(255, 1196))
                quadTo(at(278, 1205), at(331, 1224))
                quadTo(at(313, 1222), at(280, 1229))
                quadTo(at(234, 1241), at(167, 1163))
            }
            shape(.shadow, at(6, 654)) {
                quadTo(at(0, 928), at(74, 1188))
                lineTo(at(46, 1077))
                quadTo(at(46, 993), at(41, 727))
            }
            shape(.periwinkle, at(2, 1125)) {
                quadTo(at(29, 907), at(7, 874))
                quadTo(at(9, 1073), at(53, 1158))
            }
            for (x, y, w) in [
                (63.0, 1311.0, 32.0), (113, 1312, 52), (196, 1305, 65), (270, 1290, 70), (331, 1268, 71),
            ] {
                let a = at(x, y)
                shape(.periwinkle, a) {
                    quadTo(at(x + 19, y - 43), at(x - w * 0.8, y - 91))
                    quadTo(at(x - w * 0.3, y - 38), at(x - 21, y - 5))
                    quadTo(at(x - 12, y - 6), a)
                }
                path(.shadow, 1.23, a) {
                    quadTo(at(x + 15, y - 37), at(x - w * 0.6, y - 72))
                }
            }
        }

        // A long fold turns over at the outside hem.
        let crest = at(276, 1086)
        inked(.periwinkle, .lead, 1.42, at(80, 528)) {
            quadTo(at(139, 777), crest)
            cubicTo(at(225, 1115), at(268, 1111), at(216, 1165))
            quadTo(at(203, 1176), at(167, 1174))
            lineTo(at(74, 811))
        }
        inked(.silk, .lead, 1.43, at(63, 516)) {
            cubicTo(at(130, 547), at(174, 733), at(207, 812))
            quadTo(at(175, 832), at(201, 891))
            quadTo(at(243, 955), crest)
            quadTo(at(241, 1052), at(211, 1105))
            quadTo(at(181, 1117), at(132, 1183))
            quadTo(at(68, 1020), at(63, 516))
        }
        shape(.periwinkle, at(103, 579)) {
            quadTo(at(175, 847), at(197, 862))
            quadTo(at(162, 781), at(183, 757))
            quadTo(at(129, 600), at(103, 579))
        }
        shape(.ice, at(170, 825)) {
            quadTo(at(189, 906), at(247, 1047))
            quadTo(at(216, 1026), at(201, 1092))
            quadTo(at(193, 934), at(170, 825))
        }
        shape(.periwinkle, at(143, 809)) {
            quadTo(at(173, 1000), at(208, 1106))
            quadTo(at(159, 1048), at(137, 890))
        }

        // Two suspended edges cast alternating crescents of shadow.
        for outer in [false, true] {
            let count = outer ? 6 : 8

            func knot(_ j: Int) -> CGPoint {
                let k = Double(j) / Double(count)
                let x = outer ? 154 + 45 * k : 72 + 42 * k
                let y = mix(outer ? 744 : 621, outer ? 1161 : 1202, k)
                let sway = 12 * sin(k * 4.6 + p.time * 2.37) * p.air

                return at(x + sway, y)
            }
            for j in (0..<count).reversed() {
                let a = knot(j)
                let b = knot(j + 1)
                let sign = j.isMultiple(of: 2) ? 1.0 : -1.0
                let m = a.to(b, 0.51) + pt(sign * (39 + 7 * cos(p.time * 2.37 + Double(j))), 0)
                let back = pt(21, -16)

                if sign > 0 {
                    shape(.periwinkle, a) {
                        quadTo(m, b)
                        quadTo(m + back * 1.3, a + back)
                        lineTo(a)
                    }
                    shape(.shadow.alpha(0.65), b) {
                        quadTo(m + back, b - pt(-2, 53))
                        quadTo(m + back * 0.68, b)
                    }
                } else {
                    shape(.periwinkle, a) {
                        quadTo(m, b)
                        quadTo(b - pt(22, 28), b + pt(-40, 7))
                        quadTo(a.to(b, 0.51) + pt(-21, 0), a)
                    }
                }
                shape(.silk, a) {
                    quadTo(m, b)
                    quadTo(a.to(b, 0.5) + pt(2, -14), a)
                }
                path(.lead, 1.13, a) { quadTo(m, b) }
            }
        }
        for (x, y, r) in [(222.0, 1020.0, 18.1), (123, 1232, 20.6)] {
            let center = at(x, y)
            clasp(center.x, center.y, r, 0.14 * side)
        }
    }
}
