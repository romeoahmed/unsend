extension Canvas {
    func sideMane(_ p: Pose, streaming: Bool = false) {
        inProfile(p) {
            let drift = p.drift
            let f = p.curl
            let tip = 44 * p.sway + 126 * p.air + 319 * drift
            let pull = 31 * f - 249 * drift
            let wind = pt(tip, pull)
            profileHorns(far: true)
            inked(.silk, .plum, 3.35, 199, 454) {
                cubicTo(257, 186, 515, 174, 640, 283)
                quadTo(752, 389, 735, 541)
                quadTo(696, 483, 650, 465)
                if streaming {
                    quadTo(730, 512, 675, 537)
                } else {
                    quadTo(730, 577, 749 + tip, 819 + pull)
                }
                lineTo(416, 602)
                lineTo(329, 709)
                lineTo(219, 555)
            }
            shape(.shadow, 388, 235) {
                quadTo(567, 182, 689, 348)
                quadTo(596, 233, 388, 235)
            }
            shape(.shadow, 473, 293) {
                quadTo(659, 289, 728, 552)
                quadTo(665, 410, 614, 383)
                quadTo(697, 505, 706, 540)
                quadTo(643, 443, 577, 422)
                lineTo(603, 451)
                quadTo(548, 379, 467, 359)
            }
            if streaming {
                inked(.periwinkle, .lead, 2.4, 409, 553) {
                    quadTo(422, 741, 311 + 22 * f, 817)
                    quadTo(403, 796, 453, 658)
                    quadTo(518, 729, 559, 635)
                }
                return
            }
            shape(.shadow, 278, 610) {
                lineTo(437, 497)
                lineTo(496, 714)
                lineTo(424, 676)
                quadTo(369, 818, 301 + 47 * f, 874 + pull * 0.42)
                quadTo(345, 773, 319, 742)
                quadTo(312, 823, 242 + 24 * f, 839 + pull * 0.37)
                quadTo(334, 787, 278, 610)
            }
            shape(.ice, 311, 655) {
                quadTo(348, 786, 242 + 24 * f, 839 + pull * 0.37)
                quadTo(332, 806, 311, 655)
            }
            shape(.shadow, 458, 527) {
                cubicTo(581, 423, 728, 607, 772 + tip, 1033 + pull)
                quadTo(664 + tip, 826 + pull, 577, 758)
                lineTo(592, 827)
                quadTo(479, 721, 458, 527)
            }
            shape(.lead, 461, 501) {
                quadTo(543, 480, 599, 524)
                quadTo(519, 610, 529, 706)
                lineTo(493, 635)
                lineTo(471, 719)
            }
            shape(.silk, 525, 500) {
                quadTo(545, 702, 630 + tip, 971 + pull)
                quadTo(552 + tip * 0.33, 882 + pull, 558 + tip * 0.35, 779 + pull * 0.73)
                quadTo(514, 731, 525, 500)
            }
            shape(.silk, 569, 445) {
                cubicTo(661, 604, 682 + tip, 896 + pull, 886 + tip, 1013 + pull)
                quadTo(717 + tip, 923 + pull, 649 + tip * 0.37, 737 + pull * 0.49)
                quadTo(651 + tip * 0.46, 814 + pull, 720 + tip, 927 + pull)
                cubicTo(641 + tip * 0.63, 864 + pull, 577, 678, 569, 445)
            }
            shape(.ice, 575, 478) {
                cubicTo(639, 614, 742 + tip, 754 + pull, 902 + tip, 808 + pull)
                quadTo(702 + tip * 0.62, 766 + pull * 0.61, 575, 478)
            }
            shape(.shadow, 675, 494) {
                cubicTo(pt(737, 565), pt(950, 790) + wind, pt(774, 839) + wind)
                cubicTo(pt(856, 759) + wind, pt(780, 673) + wind, pt(675, 494))
            }
            let flare = pt(972, 910) + wind
            shape(.silk, 572, 458) {
                cubicTo(pt(744, 799) + wind * 0.35, pt(1046, 658) + wind, flare)
                cubicTo(pt(1031, 705) + wind, pt(719, 852) + wind * 0.36, pt(572, 458))
            }
            path(.plum, 2.4, 580, 516) { quadTo(pt(723, 754) + wind * 0.47, pt(879, 754) + wind) }
        }
    }

    func profileFringe(_ p: Pose, lift: Double) {
        let a = pt(16 * p.curl, -9 * p.sway)
        let fringe = pt(13 * p.sway + 7 * p.air, -8 * p.curl)
        let strand = pt(p.air * 34 + 29 * p.sway + 192 * p.drift, 15 * p.curl - 156 * p.drift)
        let tip = pt(60 * p.air + 45 * p.curl + 274 * p.drift, 23 * p.sway - 204 * p.drift)

        // The raised arm gathers the loose curl along the back of the cuff.
        // Keep the loose end tucked under the sleeve.
        let fold = tip - pt(8, 105) * lift
        let root = pt(282, 266)
        inked(.silk, .plum, 2.93, root) {
            cubicTo(pt(194, 281), pt(68, 535) + a, pt(166, 617) + fringe)
            quadTo(pt(123, 564) + fringe, pt(188, 397))
            quadTo(pt(118, 592) + a, pt(220, 644) + fringe)
            quadTo(pt(157, 599) + fringe, pt(175, 492))
            quadTo(pt(179, 575), pt(215, 606) + a)
            quadTo(pt(198, 581), pt(200, 529))
            quadTo(pt(210, 589), pt(255, 577) + fringe)
            quadTo(pt(223, 556), pt(237, 451))
            quadTo(pt(234, 539), pt(269, 584) + fringe)
            quadTo(pt(240, 515), pt(261, 401))
            quadTo(pt(279, 509), pt(318, 537) + a)
            quadTo(pt(302, 511), pt(290, 454))
            quadTo(pt(315, 502), pt(349, 524) + a)
            quadTo(pt(351, 581), pt(317, 621) + fringe)
            quadTo(pt(346, 605) + fringe, pt(362, 557))
            quadTo(pt(355, 613), pt(313, 653) + fringe)
            quadTo(pt(371, 621), pt(400, 584))
            quadTo(pt(376, 701) + strand * 0.4, pt(339, 764) + strand)
            quadTo(pt(374, 736) + strand, pt(383, 677) + strand)
            cubicTo(pt(358, 778) + strand, pt(381, 813) + tip, pt(271, 893) + tip)
            quadTo(pt(352, 878) + tip, pt(389, 777) + tip)
            cubicTo(pt(352, 878) + tip, pt(245, 1017) + fold, pt(366, 1048) + fold)
            quadTo(pt(289, 1009) + fold, pt(368, 896) + fold)
            quadTo(pt(334, 966) + fold, pt(375, 974) + fold)
            cubicTo(pt(327, 909) + fold, pt(457, 777) + strand, pt(449, 617) + strand * 0.29)
            quadTo(pt(466, 736) + strand, pt(411, 810) + tip)
            cubicTo(pt(572, 705) + strand, pt(398, 89), root)
        }
        shape(.shadow, 256, 380) {
            quadTo(224, 568, 251 + fringe.x, 575 + fringe.y)
            quadTo(239, 513, 256, 380)
        }
        shape(.shadow, 189, 418) {
            quadTo(157, 561, 213 + a.x, 601 + a.y)
            lineTo(191, 541)
            quadTo(219, 580, 248 + fringe.x, 573 + fringe.y)
            quadTo(193, 541, 189, 418)
        }
        path(.shadow, 1.7, 277, 276) { quadTo(187, 377, 212, 487) }
        shape(.shadow, 274, 268) {
            quadTo(306, 207, 352, 473)
            quadTo(297, 255, 274, 268)
        }
        shape(.shadow, 282, 360) {
            quadTo(296, 466, 346 + a.x, 515 + a.y)
            lineTo(337, 474)
        }
        shape(.shadow, 319, 247) {
            quadTo(345, 227, 383, 301)
            quadTo(354, 261, 319, 247)
        }
        shape(.shadow, 379, 328) {
            quadTo(478, 522, 413 + strand.x * 0.5, 648)
            quadTo(427, 455, 379, 328)
        }
        shape(.shadow, 409, 461) {
            quadTo(pt(428, 605) + strand * 0.4, pt(325, 649) + fringe)
            quadTo(pt(405, 595), pt(409, 461))
        }
        shape(.shadow, 411, 547) {
            quadTo(pt(454, 719) + strand, pt(278, 891) + tip)
            cubicTo(pt(374, 844) + tip, pt(451, 685) + strand, pt(411, 547))
        }
        shape(.shadow, pt(429, 702) + strand) {
            quadTo(pt(403, 795) + strand, pt(317, 886) + tip)
            quadTo(pt(414, 813) + tip, pt(429, 702) + strand)
        }
        path(.lead, 1.94, 348, 519) { quadTo(349, 401, 307, 352) }
        path(.ice, 1.83, 405, 486) { quadTo(pt(476, 719) + strand, pt(362, 863) + tip) }

        // A short secondary flick is inked above the fringe.
        let y = mix(554, 524, sat(p.lid)) - 4 * p.smile
        shape(.plum.alpha(ease(0.01, 0.47, p.lid)), 320, y - 7) {
            quadTo(358, y - 6, 381, y - 11)
            quadTo(358, y - 4, 336, y + 9 * p.lid)
        }
        inked(.silk, .plum, 2.2, root) {
            if p.rightProfile {
                cubicTo(pt(403, 194) + a, pt(273, 94) + a, pt(203, 158) + a)
                cubicTo(pt(267, 121) + a, pt(336, 182) + a, root)
            } else {
                cubicTo(pt(127, 199) + a, pt(351, 99) + a, pt(364, 165) + a)
                cubicTo(pt(344, 122) + a, pt(222, 178) + a, root)
            }
        }
    }
}
