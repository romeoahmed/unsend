import CoreGraphics

extension Canvas {
    func yoke(_ p: Pose, _ k: Portrait) {
        // The collar stays on the throat. The weight of the lifted arm
        // first raises the clavicle, then the deltoid and finally the cuff.
        let left = -14 * p.reach - 7 * p.turn
        let right = -59 * p.reach + 7 * p.turn
        let far = k(248, 906, 249, 874) + pt(-7 * p.reach, left)
        let near = k(837, 906, 821, 918) + pt(16 * p.reach, right)
        let wrist = k(903, 1161, 895, 1171) + pt(81 * p.reach, 1.63 * right)
        let sleeve = k(181, 1166, 201, 1149) + pt(-11 * p.reach, 1.42 * left)
        let neck = pt(22 * p.turn, 4 * p.nod)
        let silhouette = {
            self.quadTo(k(492, 750, 486, 739) + neck, k(492, 803, 497, 807))
            self.cubicTo(k(474, 908, 434, 928), far + pt(113, 10), far)
            self.cubicTo(far - pt(112, 0), sleeve - pt(49, 110), sleeve + pt(-29, 5))
            self.lineTo(sleeve + pt(4, 91))
            self.quadTo(pt(402, 1175), pt(497, 1171))
            self.quadTo(pt(766, 1185), wrist + pt(4, 91))
            self.lineTo(wrist + pt(23, 0))
            self.cubicTo(wrist + pt(41, -130), near + pt(116, -5), near)
            self.cubicTo(near + pt(-91, 4), k(625, 900, 660, 878), k(621, 804, 620, 792))
            self.quadTo(k(620, 749, 621, 724) + neck, k(636, 597, 605, 599) + neck)
        }

        let start = k(478, 622, 468, 610) + neck
        inked(.skin, .plum, 3, start, silhouette)
        stencil(start, silhouette) {
            shape(.rose.alpha(0.72), k(455, 777, 423, 824)) {
                quadTo(k(624, 774, 532, 830), k(656, 847, 653, 661))
                lineTo(673, 564)
                lineTo(434, 520)
            }

            // Cast the actual lip-synced jaw onto the neck, then crop it
            // with the shoulder silhouette as the head turns or nods.
            let fall = k(3, 11, 18, 19)
            camera(k.pivot, k.pivot + k.slide + fall, 1, k.roll) {
                shape(.plum.alpha(0.78), k(387, 518, 321, 538)) {
                    jaw(p, k)
                    lineTo(716, 456)
                }
            }
            shape(.rose, far + pt(48, 13)) {
                quadTo(far + pt(103, 27), far + pt(173, 8))
                quadTo(far + pt(147, 15), far + pt(143, 40))
            }
            shape(.rose, near + pt(-41, 12)) {
                quadTo(near + pt(-103, 27), near + pt(-174, 9))
                quadTo(near + pt(-142, 10), near + pt(-148, 40))
            }
            shape(.rose, far + pt(6, 122)) {
                quadTo(sleeve + pt(73, -77), sleeve + pt(91, 24))
                lineTo(sleeve + pt(164, 6))
            }
            shape(.rose, near + pt(-2, 115)) {
                quadTo(wrist + pt(-83, -56), wrist + pt(-97, 39))
                lineTo(wrist + pt(-166, 17))
            }
            shape(.lead, sleeve + pt(83, -82)) {
                quadTo(sleeve + pt(77, -77), sleeve + pt(75, 91))
                lineTo(sleeve + pt(124, 61))
            }
            shape(.lead, wrist + pt(-80, -67)) {
                quadTo(wrist + pt(-78, -62), wrist + pt(-76, 74))
                lineTo(wrist + pt(-122, 74))
            }
            shape(.rose.alpha(0.76), near + pt(102, 62)) {
                quadTo(wrist + pt(23, -99), wrist + pt(-27, 29))
                lineTo(wrist + pt(69, 30))
            }
            path(.ice, 2.3, far + pt(-51, 26)) { quadTo(far + pt(-32, 8), far + pt(-4, 9)) }
            oval(far.x - 38, far.y + 22, 4.2, 1.9, .ice)
            path(.ice, 1.89, near + pt(28, 11)) { quadTo(near + pt(46, 15), near + pt(54, 23)) }
        }
        for side in [-1.0, 1.0] {
            let far = side < 0
            let start = far ? sleeve : wrist
            let angle = (far ? 0.09 : -0.09) - (far ? 0.06 : 0.381) * (p.reach + p.elbowLag)
            place(start, angle) {
                if far { mirror() }
                inked(.silk, .plum, 3, -97, -9) {
                    quadTo(-32, -61, 40, -23)
                    quadTo(35, 26, 50, 57)
                    quadTo(85, 303, 217, 563)
                    lineTo(-221, 553)
                    quadTo(-73, 216, -97, -9)
                }
                shape(.shadow, -51, 80) {
                    lineTo(-147, 438)
                    lineTo(-80, 368)
                }
                shape(.shadow, 7, 120) {
                    quadTo(76, 203, 147, 499)
                    lineTo(11, 353)
                }
                path(.shadow, 2.8, -90, 4) { quadTo(-31, -43, 40, -11) }
                path(.shadow, 3.6, -94, 57) { quadTo(-5, 22, 49, 48) }
                path(.plum, 2.9, -95, 71) { quadTo(1, 35, 49, 63) }
                crystal(0, 0, 22, 24, .ice)
                pendant(0, 26, 2.14, (p.swing - angle) * side)
            }
        }
        frontSilk(p, k)
    }

    // Draw the whole seam between the stand collar and the halter panel.
    // The wind can lift either curl and reveal the fabric beneath it.
    func frontSilk(_ p: Pose, _ k: Portrait) {
        let throat = k(559, 870, 573, 862)
        let bias = 35 * k.travel
        let left = k(417, 855, 414, 844) - pt(0, 8 * p.reach)
        let right = k(696, 855, 708, 860) - pt(-9 * p.reach, 27 * p.reach)
        let a = k(295, 1094, 329, 1078)
        let sideR = k(810, 1098, 837, 1103)
        let panel = {
            self.quadTo(left + pt(-22, 110), a)
            self.cubicTo(pt(217 + bias, 1287), pt(409 + bias, 1331), pt(331 + bias, 1498))
            self.cubicTo(pt(359 + bias, 1601), pt(376 + bias, 1688), pt(382 + bias, 1781))
            self.quadTo(pt(559 + bias, 2013), pt(728 + bias, 1781))
            self.cubicTo(pt(737 + bias, 1710), pt(754 + bias, 1564), pt(781 + bias, 1498))
            self.cubicTo(pt(674 + bias, 1343), pt(894 + bias, 1285), sideR)
            self.quadTo(right + pt(17, 109), right)
            self.quadTo(right - pt(64, 12), throat - pt(0, 53))
            self.quadTo(left + pt(42, -12), left)
        }
        inked(.silk, .plum, 3, left, panel)
        stencil(left, panel) {
            place(557 + bias, 0) {
                shape(.ice, -97, 936) {
                    quadTo(-230, 998, -259, 1178)
                    quadTo(-209, 1025, -97, 985)
                    quadTo(-24, 937, 118, 992)
                    quadTo(48, 951, 9, 917)
                }
                shape(.shadow, -304, 1179) {
                    quadTo(-228, 1251, -1, 1219)
                    lineTo(71, 1205)
                    quadTo(-12, 1243, -73, 1256)
                    quadTo(179, 1245, 206, 1196)
                    lineTo(187, 1223)
                    quadTo(259, 1198, 293, 1159)
                    lineTo(262, 1378)
                    quadTo(154, 1281, 90, 1294)
                    quadTo(32, 1263, -4, 1259)
                    cubicTo(-84, 1295, -169, 1270, -209, 1348)
                }
                shape(.periwinkle, -91, 1200) {
                    quadTo(-17, 1194, -6, 1168)
                    lineTo(65, 1203)
                    quadTo(9, 1188, -91, 1200)
                }
                shape(.ice, -145, 1428) {
                    quadTo(-55, 1487, 110, 1363)
                    quadTo(41, 1465, -68, 1514)
                }
                for s in [-1.0, 1.0] {
                    scope {
                        if s < 0 { mirror() }
                        path(.lead, 1.5, 144, 1028) { cubicTo(244, 1139, 186, 1230, 134, 1294) }
                        path(.dusky, 1.78, 150, 1287) { quadTo(92, 1454, 114, 1513) }
                        shape(.periwinkle, 145, 1290) {
                            quadTo(243, 1260, 280, 1211)
                            lineTo(205, 1482)
                            quadTo(183, 1426, 128, 1430)
                            quadTo(220, 1371, 145, 1290)
                        }
                        shape(.shadow, 212, 1360) {
                            lineTo(210, 1430)
                            quadTo(176, 1439, 121, 1423)
                        }
                        shape(.ice, 12, 1623) {
                            quadTo(76, 1541, 144, 1520)
                            quadTo(67, 1621, 12, 1623)
                        }
                        shape(.periwinkle, 11, 1807) {
                            quadTo(132, 1748, 168, 1682)
                            quadTo(107, 1740, 11, 1773)
                        }
                        path(.dusky, 2.1, 155, 1283) { cubicTo(130, 1414, 203, 1529, 157, 1773) }
                        for j in 0...15 {
                            let point = cubic(
                                pt(165, 1268), pt(164, 1427), pt(222, 1527), pt(166, 1781), Double(j) / 15)
                            crystal(point.x, point.y, 6.1, 12, .silk)
                        }
                    }
                }
            }
            for s in [-1.0, 1.0] {
                let start = s < 0 ? left : right
                let end = s < 0 ? a : sideR
                let join = start + pt(s < 0 ? -22 : 17, s < 0 ? 110 : 109)
                let piped = start + pt(-12 * s, 0)

                shape(.periwinkle, start) {
                    quadTo(join, end)
                    lineTo(end - pt(13 * s, 0))
                    quadTo(join - pt(12 * s, 0), piped)
                }
                path(.dusky, 1.83, piped) { quadTo(join - pt(12 * s, 0), end - pt(13 * s, 0)) }
                beads(start, join, end, divisions: 8) { _, at in
                    crystal(at.x - s * 6.5, at.y, 3.3, 6, .ice)
                }
                let hook = quadratic(start, join, end, 0.69) - pt(12 * s, 0)
                path(.lead, 2.2, throat) { quadTo(throat + pt(69 * s, 78), hook) }
                path(.shadow, 2.3, throat + pt(0, 23)) {
                    quadTo(throat + pt(75 * s, 92), hook + pt(7 * s, 21))
                }
                for f in [0.33, 0.72] {
                    let at = quadratic(throat, throat + pt(69 * s, 78), hook, f)
                    flower(at.x, at.y, 6.3)
                }
            }
        }
        standCollar(k, throat, left, right)
        let drop = [44.0, 101, 163, 224, 294, 370, 451]
        let widths = [31.0, 61, 41, 37]
        var previous = throat
        for (i, v) in drop.enumerated() {
            let x = throat.x + 23 * k.travel * min(1, v / 164)
            let y = throat.y + v
            let length = i < 3 ? 20.0 : i == 6 ? 29.0 : 25.0
            let width = i < 3 ? 14.7 : 20.8

            line(previous, pt(x, y - length - 13), 2.15, .lead)
            line(pt(x, y - length - 13), pt(x, y), 2.15, .lead)
            previous = pt(x, y + length)
            if i < widths.count {
                let radius = widths[i]
                strip(
                    [
                        pt(x - radius, y), pt(x, y - length - 13), pt(x + radius, y), pt(x, y + length + 11),
                        pt(x - radius, y),
                    ], 2.51, .dusky)
                for s in [-1.0, 1.0] { flower(x + radius * s, y, 6.5) }
            }

            if i > 0 { flower(x, y - length - 12, 6.9) }
            crystal(x, y, width, length, .periwinkle)
        }
        flower(throat.x, throat.y, 20)
    }

    private func standCollar(_ k: Portrait, _ throat: CGPoint, _ left: CGPoint, _ right: CGPoint) {
        let top = k(559, 824, 570, 821)
        let rimL = k(480, 778, 476, 772)
        let rimR = k(636, 778, 630, 777)
        let edge = {
            self.quadTo(rimL + pt(2, 52), left)
            self.quadTo(throat + pt(-68, 20), throat)
            self.quadTo(throat + pt(71, 17), right)
            self.quadTo(rimR + pt(-3, 62), rimR)
            self.cubicTo(rimR + pt(-18, 11), top + pt(15, -42), top)
            self.cubicTo(top - pt(17, 41), rimL + pt(19, 13), rimL)
        }
        inked(.silk, .plum, 2.8, rimL, edge)
        stencil(rimL, edge) {
            shape(.periwinkle, rimL) {
                quadTo(rimL + pt(36, 103), throat)
                lineTo(left + pt(0, 26))
                lineTo(left)
            }
            shape(.periwinkle, rimR) {
                quadTo(rimR + pt(-4, 94), throat)
                lineTo(right + pt(0, 34))
                lineTo(right)
            }
            for side in [-1.0, 1.0] {
                let near = side > 0
                let rim = near ? rimR : rimL
                let end = near ? right : left
                path(.dusky, 2.34, rim + pt(0, 15)) {
                    cubicTo(rim + pt(-36 * side, 27), top + pt(side * 14, -24), throat + pt(side * 12, -15))
                }
                path(.dusky, 2.18, throat + pt(16 * side, -7)) {
                    quadTo((throat + end) * 0.5 + pt(side * 17, 12), end + pt(-8 * side, -16))
                }
                shape(.ice, top + pt(11 * side, -3)) {
                    quadTo(rim + pt(-14 * side, 18), rim + pt(-23 * side, 38))
                    lineTo(throat + pt(side * 29, -26))
                }
            }
            path(.plum, 2.2, top) { quadTo(top + pt(3, 17), throat) }
        }
    }
}
