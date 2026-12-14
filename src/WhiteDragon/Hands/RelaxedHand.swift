import CoreGraphics

extension Canvas {
    // Frontal and rear views share the silhouette. Widen the base of the
    // thumb into the hand in both views, keeping the whole web unbroken.
    func relaxedHand(_ p: Pose, curl: Double = 0, palm: Bool = false) {
        let open = ease(0.16, 0.95, p.reach) * (1 - 0.64 * curl)
        let sway = 13 * p.curl + 7 * sin(p.time * 3.4)
        let gravity = 0.115 * curl

        func at(_ x: Double, _ y: Double) -> CGPoint {
            let end = ease(596, 1065, y)
            let base = 1.067 + 0.397 * (1 - ease(220, 500, y))
            let thumb = (1 - ease(132, 187, x)) * ease(413, 732, y)
            let fan = (x - 289) * (0.39 * open - 0.115 * curl) - 13 * curl + sway

            return pt((x - 350) * base + end * fan - 38 * thumb * open, y - end * gravity * (y - 473))
        }
        camera(pt(0, 181), .zero, 0.098) {
            let edge = {
                self.cubicTo(at(446, 382), at(503, 428), at(506, 559))
                self.quadTo(at(505, 625), at(520, 754))
                self.quadTo(at(521, 831), at(485, 902))
                self.cubicTo(at(469, 949), at(441, 929), at(450, 886))
                self.cubicTo(at(478, 790), at(461, 786), at(450, 694))
                self.cubicTo(at(436, 722), at(462, 817), at(440, 879))
                self.quadTo(at(422, 990), at(391, 1032))
                self.cubicTo(at(371, 1059), at(348, 1036), at(362, 975))
                self.quadTo(at(390, 872), at(376, 793))
                self.quadTo(at(367, 727), at(375, 689))
                self.cubicTo(at(353, 700), at(366, 845), at(355, 910))
                self.quadTo(at(351, 1031), at(341, 1089))
                self.cubicTo(at(335, 1142), at(294, 1146), at(288, 1093))
                self.cubicTo(at(281, 978), at(296, 790), at(276, 682))
                self.cubicTo(at(262, 731), at(268, 780), at(262, 862))
                self.cubicTo(at(257, 913), at(281, 1063), at(238, 1057))
                self.cubicTo(at(206, 1056), at(201, 924), at(194, 851))
                self.cubicTo(at(190, 826), at(204, 714), at(184, 593))
                self.quadTo(at(153, 655), at(147, 679))
                self.cubicTo(at(136, 788), at(47, 842), at(65, 769))
                self.quadTo(at(81, 709), at(85, 662))
                self.quadTo(at(122, 553), at(131, 522))
                self.cubicTo(at(192, 396), at(256, 339), at(262, 203))
                self.quadTo(at(337, 178), at(435, 203))
            }
            let start = at(435, 203)
            inked(.skin, .plum, 9.8, start, edge)
            stencil(start, edge) {
                shape(.flush, at(168, 570)) {
                    quadTo(at(195, 523), at(201, 695))
                    quadTo(at(210, 725), at(194, 792))
                    quadTo(at(181, 680), at(161, 664))
                    quadTo(at(178, 582), at(168, 570))
                }
                shape(.flush, at(248, 841)) {
                    quadTo(at(256, 826), at(269, 684))
                    quadTo(at(291, 613), at(293, 760))
                    cubicTo(at(311, 825), at(288, 900), at(303, 1054))
                    lineTo(at(281, 1092))
                    lineTo(at(254, 949))
                    quadTo(at(266, 858), at(248, 841))
                }
                shape(.flush, at(265, 195)) {
                    lineTo(at(302, 198))
                    quadTo(at(302, 271), at(264, 332))
                    lineTo(at(104, 595))
                    lineTo(at(108, 386))
                }
                shape(.flush, at(444, 538)) {
                    quadTo(at(484, 627), at(452, 720))
                    lineTo(at(481, 805))
                    quadTo(at(499, 866), at(457, 955))
                    quadTo(at(466, 881), at(443, 790))
                    quadTo(at(430, 705), at(444, 659))
                    quadTo(at(459, 636), at(444, 538))
                }
                shape(.flush, at(380, 679)) {
                    quadTo(at(393, 819), at(394, 851))
                    quadTo(at(384, 943), at(369, 982))
                    lineTo(at(359, 1011))
                    quadTo(at(369, 889), at(366, 757))
                }
                if palm {
                    shape(.flush, at(168, 509)) {
                        quadTo(at(205, 479), at(256, 478))
                        quadTo(at(305, 459), at(323, 384))
                        cubicTo(at(321, 509), at(193, 551), at(183, 596))
                    }
                    shape(.rose, at(384, 331)) {
                        quadTo(at(366, 474), at(275, 538))
                        quadTo(at(362, 441), at(384, 331))
                    }
                    shape(.rose, at(246, 635)) {
                        quadTo(at(352, 503), at(483, 544))
                        quadTo(at(358, 540), at(246, 635))
                    }
                } else {
                    shape(.flush, at(302, 403)) {
                        quadTo(at(251, 520), at(274, 623))
                        quadTo(at(236, 536), at(302, 403))
                    }
                    shape(.flush, at(374, 474)) {
                        quadTo(at(403, 593), at(362, 679))
                        quadTo(at(375, 577), at(374, 474))
                    }
                }
            }
            for (x, y, turn) in [
                (109.0, 659.0, 0.19), (229, 837, 0.05), (325, 881, 0.04), (419, 827, -0.09),
                (492, 759, -0.11),
            ] {
                let k = at(x, y)
                place(k, turn) {
                    shape(.rose.alpha(0.59), -21, 3) {
                        quadTo(-5, -13, 20, 5)
                        quadTo(13, 0, -21, 3)
                    }
                }
            }

            if !palm {
                for (x, y, r) in [
                    (89.0, 755.0, 0.37), (239, 1020, -0.02), (315, 1096, 0.041), (383, 1007, 0.29),
                    (475, 894, 0.32),
                ] {
                    let k = at(x, y)
                    place(k, r - 0.26 * open * (x - 300) / 208) {
                        inked(.silk, .lead, 4.7, -14, -15) {
                            quadTo(-14, -31, 1, -29)
                            quadTo(19, -30, 16, -9)
                            cubicTo(22, 40, -19, 39, -14, -15)
                        }
                    }
                }
            }
        }
        place(0, 0, -.pi / 2) { wristCuff() }
    }

    func wristCuff() {
        let edge = {
            self.quadTo(1.7, -17.14, 7.2, -14.1)
            self.quadTo(12.7, 0, 7.9, 14.55)
            self.quadTo(1.4, 16.6, -3.86, 14)
            self.quadTo(-1.7, 0, -4.62, -14.14)
        }
        inked(.silk, .plum, 0.88, -4.62, -14.14, edge)
        stencil(-4.62, -14.14, edge) {
            shape(.periwinkle, -2, -16) {
                quadTo(9, -4, 1, 19)
                lineTo(12, 19)
                lineTo(12, -17)
            }
            for j in -1...1 {
                let x = 3.94 - Double(j * j) * 1.65
                crystal(x, Double(j) * 10.33, 6.71, 5.44, .silk)
            }
        }
    }
}
