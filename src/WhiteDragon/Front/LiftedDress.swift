import CoreGraphics

extension Canvas {
    // In the air the legs scissor. Anchor the stockings and ankle chains to
    // the two legs, and let the three layers of silk move past them.
    func liftedDress(_ p: Pose) {
        let a = p.unfolding
        let t = p.time * 3.18
        let air = 0.4 + 0.6 * a
        let reach = 0.73 + 0.27 * a
        let cross = 41 * sin(t - 0.26)
        let dip = 47 * cos(t - 1.38)

        func silk(_ x: Double, _ y: Double) -> CGPoint {
            let edge = ease(598, 1152, x)
            let hem = ease(512, 1188, y)
            let lift = air * (0.63 * edge + 0.37 * hem)
            let wave = t - 0.0052 * (x - 542) - 0.0041 * (y - 511)
            let dx = cross * hem + lift * (62 * cos(wave) + 41 * p.drift)
            let dy = dip * edge + lift * (53 + 22 * p.air) * sin(wave) - 21 * edge

            return pt(
                566 + (x - 566) * (1 - 0.49 * edge * (1 - a)) + dx,
                y + dy + (1 - air) * (135 * edge + 42 * hem))
        }
        camera(pt(566, 481), pt(0, 447), 0.894) {
            inked(.shadow, .plum, 1.57, 450, 552) {
                cubicTo(silk(297, 673), silk(282, 903), silk(327, 1017))
                quadTo(silk(389, 1058), silk(599, 1185))
                cubicTo(silk(888, 1187), silk(866, 859), silk(687, 618))
                quadTo(548, 531, 450, 552)
            }
            shape(.dusky, silk(397, 637)) {
                quadTo(silk(347, 938), silk(373, 1012))
                lineTo(silk(588, 1121))
                quadTo(silk(479, 873), silk(553, 664))
            }

            // The outward fold passes behind the nearer shin.
            let outer = {
                self.quadTo(silk(397, 560), silk(327, 659))
                self.cubicTo(silk(275, 727), silk(406, 744), silk(323, 820))
                self.cubicTo(silk(247, 886), silk(241, 904), silk(293, 938))
                self.cubicTo(silk(341, 972), silk(245, 1051), silk(381, 1068))
                self.quadTo(silk(362, 1052), silk(366, 1021))
                self.cubicTo(silk(385, 982), silk(349, 978), silk(358, 930))
                self.cubicTo(silk(363, 865), silk(401, 847), silk(383, 800))
                self.cubicTo(silk(419, 747), silk(492, 774), pt(461, 694))
                self.quadTo(pt(401, 657), pt(533, 485))
            }
            inked(.silk, .lead, 1.87, 519, 484, outer)
            stencil(519, 484, outer) {
                shape(.periwinkle, silk(349, 755)) {
                    cubicTo(silk(363, 691), silk(431, 753), silk(473, 705))
                    lineTo(silk(419, 837))
                    lineTo(silk(357, 843))
                }
                shape(.ice, silk(313, 910)) {
                    quadTo(silk(438, 766), pt(398, 706))
                    quadTo(silk(407, 812), silk(267, 879))
                }
                for (x, y) in [(347.0, 661.0), (293, 929), (314, 1012)] {
                    shape(.periwinkle, silk(x - 41, y + 103)) {
                        cubicTo(silk(x - 33, y - 6), silk(x + 12, y - 61), silk(x + 127, y + 27))
                        quadTo(silk(x + 44, y + 43), silk(x + 80, y + 156))
                    }
                    shape(.shadow, silk(x + 12, y + 55)) {
                        quadTo(silk(x + 31, y - 3), silk(x + 100, y + 8))
                        quadTo(silk(x + 62, y + 20), silk(x + 61, y + 51))
                    }
                }
            }
            let far = pt(474 + 24 * sin(t - 1.6), 1137 - 31 * cos(t - 0.79))
            let shin = {
                self.cubicTo(pt(608, 797), pt(532, 859), far + pt(30, -57))
                self.quadTo(far + pt(12, -19), far + pt(16, 5))
                self.lineTo(far + pt(-19, 11))
                self.cubicTo(far - pt(6, 131), pt(512, 929), pt(514, 563))
            }
            inked(.flush, .plum, 1.45, 557, 574, shin)
            stencil(557, 574, shin) {
                shape(.rose, 526, 692) {
                    quadTo(pt(560, 719), far + pt(-13, -15))
                    quadTo(far + pt(-16, -64), pt(480, 937))
                }
            }
            place(far, 0.246 + 0.119 * cos(t - 1.22), 0.99) { raisedHeel(far: true) }

            let knee = pt(518 + 14 * sin(t - 0.27), 780 - 9 * cos(t + 0.62))
            let foot = pt(403 + 24 * sin(t - 0.98), 994 - 15 * cos(t - 0.78) + 28 * (1 - a))
            let calf = foot.to(knee, 0.663)
            let leg = {
                self.cubicTo(pt(419, 641), knee + pt(-20, -92), knee + pt(-33, -12))
                self.cubicTo(knee + pt(-41, 34), calf + pt(-17, -40), calf + pt(-35, 23))
                self.cubicTo(calf + pt(-46, 61), foot + pt(-3, -34), foot + pt(-17, 4))
                self.quadTo(foot + pt(-10, 28), foot + pt(16, 9))
                self.cubicTo(foot + pt(24, -52), calf + pt(27, 13), knee + pt(23, 30))
                self.quadTo(knee + pt(44, 10), knee + pt(31, -31))
                self.quadTo(pt(548, 670), pt(527, 555))
                self.lineTo(477, 521)
            }
            inked(.skin, .plum, 1.81, 456, 586, leg)
            stencil(456, 586, leg) {
                shape(.flush, 434, 570) {
                    lineTo(527, 550)
                    lineTo(556, 681)
                    quadTo(516, 617, 449, 612)
                }
                shape(.flush, knee - pt(17, 30)) {
                    quadTo(knee + pt(9, 23), knee + pt(33, -8))
                    lineTo(foot + pt(31, 7))
                    lineTo(foot + pt(0, 5))
                    quadTo(calf - pt(0, 17), knee - pt(5, -19))
                }
                shape(.ice, 456, 611) {
                    quadTo(pt(461, 662), knee - pt(33, 51))
                    quadTo(pt(468, 661), pt(456, 611))
                }
                path(.rose, 1.33, knee + pt(-12, 30)) { quadTo(knee + pt(-7, 19), knee + pt(11, 13)) }
                path(.glint, 3.1, calf - pt(19, 24)) { quadTo(calf - pt(34, -5), foot - pt(13, 19)) }
            }

            // The leg chain follows the turn of the thigh.
            let garter = cubic(pt(456, 586), pt(419, 641), knee - pt(20, 92), knee - pt(33, 12), 0.48)
            let seam = quadratic(pt(527, 555), pt(548, 670), knee + pt(31, -31), 0.44)
            let knot = garter.to(seam, 0.51) - pt(0, 22)
            path(.lead, 2.1, garter) { quadTo(knot, seam) }
            beads(garter, knot, seam, divisions: 6, includeEnds: true) { i, bead in
                crystal(bead.x, bead.y, 5.3, 6.5, .pearl)
                if i == 4 {
                    line(bead, bead + pt(4, 36), 2, .lead)
                    crystal(bead.x + 2, bead.y + 14, 6, 9, .ice)
                    crystal(bead.x + 4, bead.y + 36, 7, 11, .ice)
                }
            }
            place(foot, 0.236 + 0.123 * cos(t - 1.09)) { raisedHeel(far: false) }

            inked(.silk, .lead, 1.44, 517, 485) {
                quadTo(pt(393, 571), silk(368, 715))
                quadTo(silk(386, 650), silk(426, 670))
                quadTo(pt(439, 609), pt(530, 586))
            }
            shape(.periwinkle, 494, 509) {
                quadTo(397, 581, 382, 689)
                quadTo(441, 564, 494, 509)
            }
            shape(.ice, 481, 531) {
                quadTo(426, 569, 451, 621)
                quadTo(450, 582, 481, 531)
            }
            let pin = pt(475, 545)
            let weight = pin.to(garter, 0.53) + pt(6 * p.curl - 5, 9)
            path(.lead, 1.53, pin) { quadTo(weight, garter) }
            beads(pin, weight, garter, divisions: 6) { _, bead in
                crystal(bead.x, bead.y, 4.75, 6.4, .silk)
            }

            // Wind catches the lining before the three outer lobes unfurl.
            let back = {
                self.cubicTo(silk(778, 588), silk(629, 747), silk(808, 795))
                self.cubicTo(silk(982, 834), silk(978, 678), silk(1068, 850))
                self.cubicTo(silk(1263, 736), silk(1191, 993), silk(1066, 1028))
                self.cubicTo(silk(1257, 978), silk(1097, 1127), silk(1072, 1195))
                self.cubicTo(silk(979, 1287), silk(912, 1170), silk(750, 1198))
                self.quadTo(silk(562, 1150), silk(528, 781))
            }
            inked(.periwinkle, .plum, 1.54, 625, 493, back)
            stencil(625, 493, back) {
                shape(.silk, 642, 561) {
                    cubicTo(silk(762, 900), silk(846, 821), silk(1088, 725))
                    quadTo(silk(1051, 831), silk(978, 829))
                    cubicTo(silk(806, 865), silk(799, 787), silk(826, 899))
                }
                shape(.shadow, silk(721, 680)) {
                    quadTo(silk(621, 649), silk(807, 805))
                    lineTo(silk(751, 701))
                }
                shape(.silk, silk(775, 806)) {
                    cubicTo(silk(912, 849), silk(984, 764), silk(1116, 828))
                    quadTo(silk(992, 828), silk(1028, 932))
                    quadTo(silk(929, 883), silk(775, 806))
                }
                shape(.shadow, silk(982, 952)) {
                    quadTo(silk(1024, 838), silk(1073, 815))
                    lineTo(silk(1103, 871))
                    quadTo(silk(1062, 853), silk(1066, 977))
                }
                shape(.shadow, silk(878, 1150)) {
                    quadTo(silk(1118, 1011), silk(1090, 1056))
                    quadTo(silk(1138, 1006), silk(1173, 1040))
                    quadTo(silk(1053, 1098), silk(1029, 1215))
                }
                shape(.ice, silk(919, 958)) {
                    quadTo(silk(1106, 1020), silk(1181, 994))
                    cubicTo(silk(1197, 1074), silk(979, 976), silk(940, 1169))
                }
            }

            let pane = {
                self.quadTo(pt(541, 459), pt(654, 503))
                self.quadTo(silk(731, 606), silk(679, 662))
                self.cubicTo(silk(640, 692), silk(686, 793), silk(757, 808))
                self.cubicTo(silk(910, 824), silk(938, 1009), silk(1081, 940))
                self.cubicTo(silk(1025, 977), silk(1063, 1069), silk(979, 1084))
                self.cubicTo(silk(910, 1097), silk(870, 1069), silk(806, 1109))
                self.cubicTo(silk(761, 1140), silk(799, 1243), silk(664, 1252))
                self.cubicTo(silk(516, 1290), silk(611, 1148), silk(525, 1102))
                self.quadTo(silk(483, 1078), silk(546, 1007))
                self.cubicTo(silk(580, 961), silk(469, 955), silk(530, 883))
                self.cubicTo(silk(583, 823), silk(528, 757), pt(530, 681))
                self.cubicTo(pt(532, 606), pt(461, 616), pt(483, 572))
                self.quadTo(pt(504, 515), pt(519, 480))
            }
            inked(.silk, .plum, 1.85, 519, 480, pane)
            stencil(519, 480, pane) {
                shape(.periwinkle, 607, 512) {
                    quadTo(silk(681, 709), silk(944, 837))
                    quadTo(silk(662, 831), silk(650, 748))
                    quadTo(silk(627, 619), pt(607, 512))
                }
                shape(.periwinkle, 525, 627) {
                    cubicTo(silk(629, 761), silk(590, 906), silk(937, 964))
                    cubicTo(silk(798, 922), silk(551, 786), pt(525, 627))
                }
                shape(.ice, 537, 553) {
                    cubicTo(silk(639, 768), silk(786, 857), silk(986, 957))
                    cubicTo(silk(710, 936), silk(648, 784), pt(537, 553))
                }
                shape(.shadow, silk(677, 786)) {
                    quadTo(silk(807, 930), silk(991, 921))
                    quadTo(silk(872, 942), silk(677, 786))
                }
                shape(.periwinkle, silk(514, 831)) {
                    cubicTo(silk(571, 978), silk(697, 913), silk(893, 1047))
                    quadTo(silk(518, 865), silk(488, 967))
                }
                shape(.ice, silk(549, 828)) {
                    quadTo(silk(645, 967), silk(802, 977))
                    quadTo(silk(681, 980), silk(549, 828))
                }
                shape(.periwinkle, silk(541, 737)) {
                    quadTo(silk(605, 994), silk(596, 1103))
                    quadTo(silk(605, 867), silk(661, 961))
                    quadTo(silk(541, 879), silk(541, 737))
                }
                shape(.shadow, silk(532, 780)) {
                    quadTo(silk(491, 888), silk(556, 907))
                    lineTo(silk(532, 845))
                }
                shape(.periwinkle, silk(501, 906)) {
                    cubicTo(silk(541, 863), silk(615, 971), silk(556, 1003))
                    quadTo(silk(541, 938), silk(501, 906))
                }
                shape(.periwinkle, silk(493, 991)) {
                    cubicTo(silk(527, 971), silk(601, 1074), silk(663, 1206))
                    quadTo(silk(557, 1108), silk(511, 1116))
                }
                shape(.ice, silk(682, 970)) {
                    cubicTo(silk(721, 1099), silk(754, 1032), silk(902, 1127))
                    quadTo(silk(741, 1111), silk(727, 1195))
                    quadTo(silk(724, 1029), silk(682, 970))
                }
                shape(.periwinkle, silk(653, 928)) {
                    cubicTo(silk(760, 1136), silk(776, 1074), silk(906, 1096))
                    quadTo(silk(846, 1033), silk(765, 1047))
                    quadTo(silk(712, 1041), silk(653, 928))
                }
                shape(.periwinkle, silk(566, 1097)) {
                    quadTo(silk(704, 1277), silk(771, 1132))
                    lineTo(silk(797, 1263))
                    lineTo(silk(537, 1304))
                }
                shape(.shadow, silk(580, 1277)) {
                    quadTo(silk(601, 1181), silk(721, 1192))
                    quadTo(silk(602, 1199), silk(640, 1290))
                }
                path(.shadow, 1.56, silk(541, 895)) {
                    cubicTo(silk(676, 931), silk(887, 1062), silk(1121, 1057))
                }
                for (x, y) in [(752.0, 834.0), (659, 937), (938, 1040)] {
                    let center = silk(x, y)
                    place(center, 0.34 * reach, 1.05) {
                        context.scaleBy(x: 1, y: 0.8)
                        clasp(0, 0, 23.4)
                    }
                }
            }
        }
    }
}
