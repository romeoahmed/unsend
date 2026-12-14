import CoreGraphics

extension Canvas {
    // One shared rig for the platform, the glass and the last
    // carriage. Far wing, front wing and upper arm have separate pivots.
    func profileView(_ p: Pose, full: Bool = true) {
        scope {
            context.setLineJoin(.round)
            if p.rightProfile {
                context.translateBy(x: 2 * p.eye.x, y: 0)
                mirror()
            }
            if full { profileTail(p) }
            let hip = Pose.hip
            let chest = hip + pt(0, p.breath)
            camera(hip, chest, 1, p.lean) {
                camera(pt(330, 346), pt(312, 339), 0.88, 0.053) { dragonWing(p, far: true) }
                dragonWing(p)
                tresses(p, front: false)
            }
            if full { trainOfDress(p) }
            camera(hip, chest, 1, p.lean) {
                tresses(p, front: true)
                camera(.zero, Pose.headOrigin, Pose.headScale) { sideMane(p) }
                bodice(p)
                camera(.zero, Pose.headOrigin, Pose.headScale) { profileHead(p, includeBackHair: false) }
                nearArm(p)
            }
        }
    }

    // In side view the collar is fixed to the torso. The chin slides over
    // the neckline and only the cheek lock falls forward across the silk.
    func bodice(_ p: Pose) {
        let pull = ease(0.09, 1, p.reach)
        let cap = p.shoulder
        let strap = cap + pt(7, -30)
        let throat = pt(271 - 4 * pull, 269 - 3 * pull)
        let nape = pt(315 + 4 * p.tilt, 258 - 2 * pull)
        let base = pt(255 - 3 * pull, 312 - 4 * pull)
        let cheek = (pt(280, 238) - pt(290, 249)).rotated(p.tilt) + pt(290, 249)
        let neckline = cheek + pt(-7, -10)
        let skin = {
            self.quadTo(throat - pt(5, 11), throat)
            self.quadTo(throat + pt(4, 22), base)
            self.quadTo(234, 372, 236, 422)
            self.lineTo(222, 535)
            self.lineTo(282, 522)
            self.quadTo(314, 443, 332, 364)
            self.quadTo(cap + pt(30, -3), nape)
            self.quadTo(nape - pt(9, 18), nape - pt(7, 53))
        }
        inked(.skin, .plum, 1.13, neckline, skin)
        shape(.rose, cheek + pt(-4, -6)) {
            quadTo(throat - pt(7, 14), throat + pt(4, 9))
            quadTo(nape - pt(6, 2), nape + pt(-1, 0))
            lineTo(nape - pt(10, 40))
        }
        shape(.lead, cheek + pt(-3, -4)) {
            lineTo(throat - pt(0, 11))
            quadTo(nape - pt(25, 10), nape - pt(7, 30))
            lineTo(nape - pt(13, 44))
        }

        // A single cast shadow continues from the armhole down to the
        // jeweled seam. The light cusp opens as her elbow rises.
        stencil(neckline, skin) {
            let light = 16 * ease(0.34, 1.16, p.upperAngle)
            shape(Ink.flush.to(.rose, 0.31), cap + pt(34, -11)) {
                quadTo(354, 362, 309, 482)
                lineTo(280, 426)
                cubicTo(pt(289, 397), pt(284 + light, 362), pt(262, 368))
                quadTo(cap + pt(-25, 24), cap + pt(1, 2))
            }
        }
        shape(.flush, 223, 521) {
            quadTo(250, 455, 294, 489)
            lineTo(267, 424)
            lineTo(234, 456)
        }

        let armhole = cap + pt(-34, -14)
        let crest = cap + pt(-18, -32 + 13 * ease(0.57, 1.17, p.upperAngle))
        let edge = {
            self.quadTo(crest, armhole)
            self.cubicTo(pt(244, 337), pt(263, 403), pt(299, 426))
            self.lineTo(321, 552)
            self.lineTo(275, 517)
            self.cubicTo(299, 446, 239, 462, 218, 568)
            self.lineTo(202, 623)
            self.quadTo(222, 457, 212, 411)
            self.cubicTo(161, 362, 219, 341, base.x, base.y)
            self.quadTo(throat - pt(2, -23), throat)
            self.quadTo(pt(290, 254), nape)
            self.quadTo(nape + pt(5, 21), strap)
        }
        inked(.silk, .plum, 1.41, strap, edge)
        stencil(strap, edge) {
            shape(.shadow, 179, 372) {
                quadTo(213, 422, 265, 377)
                lineTo(301, 418)
                lineTo(262, 399)
                quadTo(232, 425, 209, 425)
            }
            shape(.periwinkle, 203, 429) {
                quadTo(267, 407, 273, 385)
                lineTo(303, 414)
                lineTo(296, 480)
                quadTo(257, 453, 217, 542)
                quadTo(246, 447, 271, 449)
            }
            shape(.ice, 217, 412) {
                quadTo(242, 409, 255, 395)
                quadTo(223, 424, 218, 450)
            }
            shape(.ice, base) {
                quadTo(216, 347, 223, 390)
                lineTo(210, 377)
                lineTo(216, 403)
                quadTo(168, 365, base.x, base.y)
            }
            shape(.periwinkle, strap + pt(1, -9)) {
                quadTo(277, 269, 248, 334)
                quadTo(284, 280, strap.x, strap.y)
            }
            shape(.periwinkle, armhole) {
                quadTo(245, 338, 265, 380)
                quadTo(242, 324, armhole.x, armhole.y)
            }
            path(.plum, 1.3, nape) { quadTo(289, 254, throat.x, throat.y) }
            path(.shadow, 1.23, nape + pt(1, 7)) { quadTo(284, 262, throat.x, throat.y + 6) }
            shape(.ice, nape + pt(0, 9)) {
                quadTo(287, 264, 266, 286)
                quadTo(304, 267, 323, 275)
            }
            path(.dusky, 1.1, strap - pt(0, 6)) { quadTo(283, 275, base.x, base.y) }
            path(.dusky, 1.38, 263, 315) { cubicTo(243, 353, 269, 409, 299, 435) }
            for i in 0...13 {
                let at = cubic(pt(263, 315), pt(243, 353), pt(269, 409), pt(299, 435), Double(i) / 13)
                crystal(at.x, at.y, 2.17, 3.4, .silk)
            }
            path(.dusky, 1.6, 218, 526) { quadTo(244, 441, 283, 466) }
            path(.shadow, 1.8, 221, 469) {
                lineTo(244, 438)
                lineTo(218, 423)
            }
            crystal(231, 463, 5, 9)
            crystal(243, 439, 4, 6)
        }

        // Continue the centre chain around the front plane of the dress.
        let seam = { (t: Double) in cubic(base, pt(229, 344), pt(179, 359), pt(215, 409), t) }
        path(.dusky, 0.89, base) { cubicTo(229, 344, 179, 359, 215, 409) }
        for t in [0.125, 0.294, 0.479, 0.689, 0.887] {
            let at = seam(t)
            crystal(at.x, at.y, 2.42, 4.17, .silk)
        }
        flower(base.x + 1, base.y - 2, 4.9)
    }

    private func trainOfDress(_ p: Pose) {
        let h = p.drift
        let u = 46 * p.curl + 104 * p.air + 168 * h
        let w = 39 * p.sway
        let hem = 1341.0

        // Interior of the silk train.
        inked(.periwinkle, .lead, 1.74, 336, 552) {
            lineTo(357, 629)
            quadTo(393 + u * 0.4, 1172, 535 + u, 1218 + w)
            cubicTo(572 + u, 1264 + w, 709 + u, 1280 + w, 614 + u, 1329)
            cubicTo(576 + u, 1375, 472 + u, 1356, 342, 1327)
            cubicTo(301, 1328, 286, 1309, 254, 1319)
            quadTo(220, 1290, 194, 1307)
            quadTo(169, 1312, 184, 1270)
            cubicTo(217, 1096, 184, 938, 236, 642)
        }
        shape(.shadow, 245, 584) {
            lineTo(346, 655)
            lineTo(418 + u, 1239)
            lineTo(528 + u, 1349)
            cubicTo(381, 1355, 313, 1301, 255, 1312)
            quadTo(278, 1251, 245, 584)
        }
        shape(.silk, 203, 1111) {
            quadTo(182, 1244, 192, 1295)
            quadTo(203, 1274, 224, 1283)
            quadTo(201, 1244, 203, 1111)
        }
        path(.shadow, 1.17, 193, 1216) { quadTo(182, 1300, 216, 1300) }
        shape(.silk, 234, 518) {
            lineTo(204, 572)
            lineTo(174, 1091)
            lineTo(220, 1207)
        }

        // Left leg and shoe, with the two separate crystal chains.
        inked(.skin, .plum, 1.75, 243, 631) {
            quadTo(220, 762, 227, 877)
            quadTo(226, 909, 245, 952)
            quadTo(262, 1059, 256, 1201)
            cubicTo(250, 1252, 233, 1289, 205, 1315)
            quadTo(250, 1327, 279, 1281)
            lineTo(297, 1249)
            lineTo(288, 1200)
            quadTo(319, 950, 284, 866)
            lineTo(286, 720)
        }
        shape(.flush, 258, 1194) {
            quadTo(257, 998, 243, 946)
            lineTo(261, 992)
            lineTo(274, 1053)
        }
        shape(.flush, 226, 812) {
            quadTo(230, 901, 263, 911)
            lineTo(242, 902)
            lineTo(256, 945)
            quadTo(221, 896, 226, 812)
        }
        shape(.ice, 285, 977) {
            quadTo(307, 1051, 282, 1156)
            lineTo(286, 1093)
        }
        path(.lead, 1.4, 226, 801) { quadTo(257, 817, 294, 801) }
        for j in -2...2 {
            let u = Double(j)
            crystal(257 + 11 * u, 808 - 0.81 * u * u, 7.5, 8, .ice)
        }
        line(pt(257, 809), pt(260, 838), 1.24, .lead)
        crystal(260, 822, 5.2, 8.3)
        crystal(260, 838, 3, 6)
        profileShoe(p)

        // Slit and cascading, embroidered over-skirt.
        let train = { [self] in
            quadTo(264, 506, 307, 525)
            lineTo(357, 574)
            cubicTo(481 + u * 0.7, 817, 404 + u * 0.49, 1201, 542 + u, 1236 + w)
            quadTo(594 + u, 1256 + w, 636 + u, 1277 + w)
            quadTo(660 + u, 1312, 614 + u, 1328)
            cubicTo(550 + u, 1372, 457 + u, 1367, 381, 1341)
            quadTo(304, 1330, 300, 1211)
            cubicTo(328, 954, 277, 801, 249, 711)
            quadTo(187, 1038, 228, 1156)
            lineTo(205, 1179)
            lineTo(168, 1110)
            quadTo(195, 866, 215, 636)
        }
        inked(.silk, .plum, 1.74, 233, 522, train)
        stencil(233, 522, train) {
            let end = 415 + u
            let edge = pt(571 + u, 1263 + w)
            shape(.periwinkle, 265, 577) {
                quadTo(292, 729, 321, 780)
                quadTo(315, 1031, 331, 1170)
                quadTo(360 + u * 0.4, 1244, end, hem + 11)
                quadTo(292, 1323, 301, 1196)
                quadTo(339, 1029, 258, 733)
            }
            shape(.shadow, 315, 570) {
                cubicTo(367, 760, 345 + u, 1169, end, 1282 + w)
                lineTo(525 + u, 1347)
                quadTo(407 + u, 1355, 383, 1320)
                quadTo(322, 1028, 315, 570)
            }
            shape(.ice, 313, 605) {
                cubicTo(411 + u * 0.31, 966, 365 + u, 1207, edge.x, edge.y)
                lineTo(629 + u, 1297 + w)
                quadTo(367 + u, 1287, 313, 605)
            }
            shape(.periwinkle, 398 + 0.52 * u, 874) {
                quadTo(445 + 0.46 * u, 1167, 540 + u, 1243 + w)
                quadTo(408 + u, 1212, 398 + 0.52 * u, 874)
            }
            shape(.ice, 230, 588) {
                lineTo(203, 997)
                lineTo(176, 1113)
                lineTo(218, 661)
            }
            path(.periwinkle, 2.8, 189, 1087) { quadTo(176, 1129, 214, 1160) }
            path(.dusky, 2.4, 301, 1194) { quadTo(308, 1329, 484 + u, 1346) }
            path(.ice, 5, 314, 1189) { quadTo(327, 1320, 499 + u, 1340) }
            for i in 0..<7 {
                let u0 = Double(i) / 6
                let x = 363 + (232 + u) * u0
                let y = 1316 + 25 * sin(u0 * .pi) + (0.43 * w - 12) * u0
                place(x, y, -0.17 + 0.3 * cos(u0 * tau)) {
                    shape(.periwinkle, -31, -43) {
                        quadTo(28, 29, 36, -2)
                        quadTo(5, -18, -31, -43)
                    }
                    path(.shadow, 1.53, -28, 1) {
                        quadTo(2, 16, 17, 1)
                        quadTo(11, -5, 32, -8)
                    }
                }
            }
        }
        for (x, y, r) in [(195.0, 1072.0, 18.0), (331, 1173, 19), (398 + 0.14 * u, 1271, 22)] {
            crystal(x, y - r - 11, 5, 8)
            clasp(x, y, r)
        }
        waist(p)
    }

    func waist(_ p: Pose) {
        // Hip chains retain a little inertia after she stops moving.
        path(.lead, 2.1, 204, 580) { quadTo(257, 666, 323, 592) }
        path(.ice, 1.4, 204, 576) { quadTo(257, 664, 323, 589) }
        beads(pt(205, 579), pt(258, 666), pt(323, 592), divisions: 18, includeEnds: true) { _, bead in
            disc(bead, 2.5, .lead)
            disc(bead.x + 0.2, bead.y, 1.71, .ice)
        }
        pendant(202, 577, 1.06, p.swing)
        pendant(225, 611, 0.96, p.swing + 0.02)
        pendant(278, 612, 0.98, p.swing - 0.05)
        crystal(247, 619, 12, 19)
        crystal(247, 654, 13, 19)
        crystal(247, 689, 11, 15)
        pendant(247, 703, 0.94, p.swing)
        clasp(242, 560, 29, -0.08)
    }
}
