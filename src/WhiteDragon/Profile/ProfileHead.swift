import CoreGraphics

extension Canvas {
    // Draw the far locks behind the collar and the face above it. Both
    // layers rotate about the neck and keep the same eye under the lens.
    func inProfile(_ pose: Pose, _ draw: () -> Void) {
        camera(profileNeckPivot, profileNeckPivot, 1, pose.tilt) {
            camera(pt(300, 553), profileEyeCenter, 0.46, 0, draw)
        }
    }

    func profileHead(_ p: Pose, includeBackHair: Bool = true, streaming: Bool = false) {
        if includeBackHair { sideMane(p, streaming: streaming) }
        inProfile(p) {
            let f = p.curl

            // Only the nearer temple is visible in a true profile.
            inked(.skin, .plum, 3.21, 429, 533) {
                quadTo(504, 507, 621, 527)
                quadTo(633, 530, 617, 535)
                quadTo(505, 581, 438, 610)
            }
            shape(.rose, 441, 551) {
                quadTo(479, 521, 606, 530)
                quadTo(497, 542, 470, 588)
            }
            shape(.flush, 466, 541) {
                quadTo(509, 524, 588, 535)
                lineTo(489, 565)
                quadTo(489, 547, 466, 541)
            }
            path(.lead, 1.7, 463, 535) { quadTo(520, 524, 594, 531) }
            path(.rose, 3.6, 474, 564) { quadTo(486, 548, 465, 543) }
            profileSkin(p)
            profileEye(p)
            let gust = pt(31 * p.sway, 13 * f)
            inked(.silk, .plum, 2.4, 509, 373) {
                cubicTo(pt(650, 334), pt(708, 622) + gust, pt(829, 496) + gust)
                cubicTo(pt(781, 633) + gust, pt(653, 504) + gust, pt(598, 429))
                quadTo(553, 404, 519, 430)
            }
            shape(.shadow, 513, 380) {
                quadTo(606, 372, 672 + gust.x, 482 + gust.y)
                quadTo(616, 423, 558, 412)
            }
            profileHorns(far: false)
            var fringe = p
            if streaming {
                fringe.air = 0.25 * p.air
                fringe.drift = 0.052
            }
            profileFringe(fringe, lift: streaming ? 0 : ease(0.42, 1.07, p.upperAngle))
            if p.rightProfile {
                // The small stud sits on the near lobe, below the bare horn.
                inked(.silk, .lead, 2.6, 439, 399) {
                    cubicTo(547, 391, 501, 494, 594, 509)
                    quadTo(541, 522, 506, 484)
                    quadTo(535, 517, 546, 519)
                    quadTo(473, 505, 462, 453)
                }
                path(.shadow, 4.1, 470, 422) { quadTo(495, 473, 520, 488) }
                place(483, 577, 0.62 * p.swing - p.tilt) {
                    crystal(0, 0, 8, 11, .ice)
                    path(.lead, 2.3, 0, 8) { lineTo(0, 37) }
                    crystal(0, 42, 8.6, 15, .silk)
                }
            } else {
                place(513, 502, 0, streaming ? 1.31 : 1.74) {
                    templeDrop(0.77 * p.swing - p.tilt - 0.76 * p.drift, p)
                }
                clasp(506, 438, 69, 0.056)
            }
        }
    }

    private func profileSkin(_ p: Pose) {
        let gap = p.lip * 13
        let round = p.roundness * 3
        let lower = pt(256 - round, 676 + gap * 0.63)
        let contour = {
            self.quadTo(242, 571, 214, 609)
            self.quadTo(219, 621, 232, 636)
            self.quadTo(237, 644, 237, 656)
            self.quadTo(240, 662, 256 - round, 666)
            self.quadTo(254 - round, 668, lower.x, lower.y)
            self.quadTo(273, 696 + gap * 0.53, 278, 720 + gap * 0.51)
            self.quadTo(280, 730 + gap * 0.51, 294, 727 + gap * 0.43)
            self.cubicTo(316, 723, 396, 697, 426, 655)
            self.lineTo(411, 389)
            self.lineTo(256, 321)
            self.quadTo(245, 421, 258, 544)
        }
        inked(.skin, .plum, 3.16, 258, 544, contour)
        stencil(258, 544, contour) {
            shape(.rose.alpha(0.69), 227, 592) {
                lineTo(268, 570)
                quadTo(238, 501, 286, 504)
                quadTo(319, 531, 356, 527)
                quadTo(373, 557, 329, 619)
                quadTo(373, 604, 362, 613)
                quadTo(349, 639, 313, 655)
                quadTo(396, 625, 426, 544)
                lineTo(432, 321)
                lineTo(222, 331)
            }
            shape(.flush, 253, 488) {
                quadTo(301, 479, 340, 511)
                lineTo(262, 500)
            }
            if p.glow > 0 {
                gradient(.rose.alpha(0.26 * p.glow), .rose.alpha(0), pt(213, 615), pt(335, 575))
            }
            shape(.ice.alpha(0.73), 216, 609) {
                quadTo(221, 606, 227, 609)
                lineTo(219, 615)
            }
        }
        let corner = 273 + 8 * p.spread - 4 * p.roundness
        let rise = 19 * p.smile
        let mouth = {
            self.quadTo(262, 665 - rise * 0.12, corner, 670 - rise)
            self.quadTo(262, 668.6 - rise * 0.12 + gap, 255 - round, 666 + gap * 0.76)
        }
        shape(.plum, 255 - round, 666, mouth)
        stencil(255 - round, 666, mouth) {
            oval(
                267 - round, 671 + gap * 0.65 - 0.38 * rise, 7.7 + 6 * p.spread, 3.7 + gap * 0.41,
                .rose.alpha(ease(0, 3, gap)))
            path(.ice.alpha(p.spread * ease(2, 5, gap)), 2.78, 255, 669) {
                quadTo(264, 667 - rise * 0.12, corner, 669 - rise)
            }
        }
        path(.ice, 2.4, 262, 676 + gap * 0.68) { quadTo(267, 678 + gap * 0.68, 273, 677 + gap * 0.68) }
    }

    private func profileEye(_ p: Pose) {
        let k = sat(p.lid)
        let inner = 548 + 10 * (1 - k)
        let outer = mix(554, 524, k) - 4 * p.smile
        let strain = 5 * p.tension - 9 * p.worry
        let first = mix(579 - 24 * p.smile, 519, k)
        let second = mix(578 - 26 * p.smile, 535, k)
        let lower = mix(579 - 24 * p.smile, 600, k)
        let corner = mix(578 - 26 * p.smile, 575, k)

        shape(.lead, 233, 482 + strain) {
            quadTo(281, 454 - strain, 323, 469 - strain)
            quadTo(291, 462 - strain, 233, 487 + strain)
        }
        shape(.rose.alpha(0.85), 253, 494) {
            quadTo(294, 480, 335, 519)
            quadTo(275, 480, 260, 513)
        }
        path(.lead, 1.85, 260, inner - 28) { quadTo(299, first - 17, 335, outer - 13) }
        if k > 0.001 {
            let eyelids = {
                self.cubicTo(296, first, 315, second, 350, outer)
                self.cubicTo(321, corner, 292, lower, 258, inner)
            }
            stencil(258, inner, eyelids) {
                rect(235, 476, 145, 133, .ice)
                let at = pt(300 + 2.1 * p.gaze, 553 + 11 * (1 - k) + p.lookDown)
                drawIris(at, 22, 36, p)
                shape(.plum.alpha(0.21), 247, inner + 16) {
                    cubicTo(293, first + 19, 308, second + 17, 355, outer + 13)
                    lineTo(377, 461)
                    lineTo(241, 459)
                }
            }

            let color = Ink.lead.alpha(ease(0.12, 0.42, k))
            let rim = cubic(pt(258, inner), pt(292, lower), pt(321, corner), pt(350, outer), 0.46)
            shape(color, rim - pt(11, -6)) {
                quadTo(rim + pt(18, -4), rim + pt(29, -14))
                quadTo(rim + pt(13, 2), rim - pt(11, -6))
            }
            path(color, 1.76, rim + pt(4, -1)) { lineTo(rim + pt(2, 3)) }
        }
        shape(.plum, 245, inner + 5) {
            cubicTo(278, first - 14, 306, second - 17, 344, outer - 7)
            quadTo(361, outer - 7, 381, outer - 11)
            quadTo(361, outer - 1, 350, outer + 2)
            lineTo(329, outer + 34 * k)
            quadTo(337, outer + 16 * k, 340, outer + 2)
            cubicTo(309, second + 1, 286, first + 1, 245, inner + 5)
        }
        shape(.plum.alpha(ease(0.03, 0.42, k)), 288, inner - 13 * k) {
            quadTo(268, inner - 14 * k, 254, inner - 8 * k)
            quadTo(272, inner - 1, 287, inner + 4 - 15 * k)
        }
        path(.lead, 1.48, 309, second - 7) { quadTo(342, outer - 5, 363, outer - 4) }
    }

    func profileHorns(far: Bool) {
        if far {
            inked(.periwinkle, .plum, 2.4, 353, 254) {
                quadTo(480, 127, 428, 64)
                quadTo(474, 76, 477, 121)
                quadTo(497, 180, 497, 275)
            }
            for i in 0...4 {
                let y = 181 - Double(i) * 23
                let x = [419.0, 431, 440, 442, 438][i]
                path(.plum, 2.2, x, y) { quadTo(455, y - 12, 481 - Double(i) * 4, y + 2) }
            }
            shape(.shadow, 464, 89) {
                quadTo(486, 162, 447, 212)
                lineTo(479, 225)
                lineTo(489, 153)
            }
            return
        }
        inked(.silk, .plum, 3.3, 422, 291) {
            quadTo(463, 277, 464, 234)
            quadTo(476, 211, 476, 202)
            quadTo(488, 184, 486, 163)
            quadTo(501, 144, 501, 126)
            quadTo(512, 121, 522, 88)
            quadTo(534, 82, 543, 61)
            quadTo(576, 32, 610, 26)
            quadTo(554, 74, 554, 136)
            quadTo(553, 189, 568, 221)
            quadTo(569, 239, 581, 261)
            quadTo(565, 292, 576, 323)
            quadTo(558, 337, 548, 383)
            lineTo(454, 439)
            quadTo(412, 341, 422, 291)
        }
        shape(.shadow, 421, 293) {
            quadTo(432, 344, 496, 366)
            quadTo(551, 341, 548, 245)
            quadTo(553, 211, 548, 172)
            quadTo(557, 215, 575, 255)
            quadTo(564, 294, 575, 323)
            quadTo(547, 355, 553, 382)
            lineTo(464, 422)
        }

        let cuts: [(CGPoint, CGPoint, CGPoint)] = [
            (pt(426, 290), pt(476, 274), pt(575, 324)),
            (pt(461, 241), pt(498, 231), pt(579, 261)),
            (pt(476, 202), pt(504, 189), pt(569, 225)),
            (pt(486, 163), pt(512, 148), pt(556, 169)),
            (pt(501, 126), pt(523, 115), pt(555, 135)),
            (pt(523, 89), pt(542, 84), pt(562, 99)),
            (pt(544, 61), pt(557, 60), pt(574, 76)),
        ]
        for (i, cut) in cuts.enumerated() {
            let (a, b, c) = cut
            let width = 3.4 - Double(i) * 0.269
            let stop = pt(mix(b.x, c.x, 0.82), c.y)
            path(.plum, width, a) {
                quadTo(a.to(b, 0.46) + pt(0, i == 0 ? 6 : -3), b)
                quadTo(b.to(stop, 0.6) - pt(-7, 7), stop)
            }
            shape(.shadow, b) {
                quadTo(b.to(c, 0.71), c)
                lineTo(stop)
            }
        }
        path(.lead, 2.5, 433, 292) { quadTo(468, 330, 498, 366) }
        path(.periwinkle, 1.54, 537, 205) { quadTo(546, 213, 537, 276) }
    }
}
