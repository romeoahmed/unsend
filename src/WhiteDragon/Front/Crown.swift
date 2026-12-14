import CoreGraphics

extension Canvas {
    func cranium(_ k: Portrait) {
        shape(.shadow, k(325, 650, 295, 660)) {
            cubicTo(k(151, 345, 189, 395), k(383, 187, 353, 213), k(525, 201, 445, 228))
            cubicTo(k(696, 178, 657, 175), k(927, 332, 829, 337), k(903, 679, 812, 650))
            quadTo(k(817, 562, 746, 550), k(759, 660, 654, 632))
            quadTo(k(615, 602, 559, 533), k(477, 608, 423, 589))
            lineTo(k(349, 627, 314, 613))
        }
        shape(.shadow, k(284, 509, 265, 520)) {
            cubicTo(k(235, 269, 210, 336), k(389, 186, 393, 206), k(530, 205, 448, 230))
            cubicTo(k(732, 159, 645, 173), k(843, 370, 755, 310), k(860, 577, 791, 514))
            quadTo(k(776, 440, 682, 358), k(676, 412, 593, 395))
            lineTo(k(721, 566, 651, 557))
            lineTo(k(500, 367, 442, 379))
        }
        shape(.silk, k(345, 384, 285, 421)) {
            quadTo(k(435, 181, 377, 239), k(526, 217, 441, 250))
            cubicTo(k(578, 175, 517, 174), k(699, 230, 665, 229), k(743, 319, 699, 312))
            quadTo(k(716, 288, 643, 277), k(652, 263, 574, 261))
            quadTo(k(691, 292, 611, 276), k(727, 357, 619, 296))
            quadTo(k(646, 287, 556, 248), k(600, 276, 493, 244))
            lineTo(k(501, 319, 446, 318))
        }
        path(.ice, 2.1, k(587, 203, 485, 223)) {
            quadTo(k(674, 210, 600, 201), k(743, 307, 710, 300))
        }

        // The crown continues behind each ear. Keep the broken strands
        // running downwards so there is no hard edge across the nape.
        shape(.lead, k(353, 473, 307, 465)) {
            quadTo(k(380, 620, 319, 580), k(369, 655, 320, 632))
            quadTo(k(376, 695, 317, 678), k(432, 738, 378, 711))
            lineTo(k(400, 674, 350, 651))
            lineTo(k(511, 730, 451, 718))
            lineTo(k(648, 726, 590, 710))
            quadTo(k(707, 633, 588, 652), k(734, 628, 650, 640))
            quadTo(k(752, 619, 679, 622), k(767, 695, 674, 695))
            quadTo(k(783, 643, 697, 591), k(762, 510, 680, 486))
        }
        shape(.silk, k(820, 492, 732, 466)) {
            quadTo(k(858, 687, 774, 699), k(969, 769, 907, 743))
            quadTo(k(842, 725, 769, 650), k(815, 624, 724, 580))
        }
        shape(.silk, k(268, 466, 261, 458)) {
            quadTo(k(258, 630, 208, 662), k(204, 739, 184, 686))
            quadTo(k(286, 664, 256, 636), k(316, 465, 274, 481))
        }
        for side in [-1.0, 1] {
            let far = side < 0
            let ear = far ? k(361, 613, 342, 613) : k(720, 613, 636, 583)
            place(ear, -0.076 * k.travel) {
                context.scaleBy(x: far ? -1 + 0.37 * k.travel : 1, y: 1)
                inked(.skin, .plum, 2.9, far ? -8 : -36, -30) {
                    cubicTo(36, -50, 98, -42, 140, -27)
                    quadTo(146, -24, 134, -19)
                    quadTo(70, 9, far ? 1 : -45, far ? 31 : 38)
                }
                shape(.rose, -1, -20) {
                    quadTo(63, -36, 124, -25)
                    quadTo(65, -3, 40, 11)
                    quadTo(58, -15, 38, -13)
                    quadTo(9, -10, 9, 19)
                }
                shape(.flush, 64, -27) {
                    quadTo(110, -29, 85, -11)
                    lineTo(59, 3)
                    quadTo(83, -15, 64, -27)
                }
                shape(.ice.alpha(0.71), 83, -26) {
                    quadTo(89, -22, 76, -9)
                    lineTo(96, -24)
                }
                path(.lead, 1.55, 17, -22) { quadTo(65, -33, 101, -27) }
                path(.lead, 1.9, 27, 8) { quadTo(54, -17, 16, -15) }
            }
        }
    }

    // Plates overlap around an off-centre ridge. Each seam flattens at the
    // crest before turning down and disappearing around the back of the horn.
    private func crest() {
        let plates: [(CGPoint, CGPoint, CGPoint)] = [
            (pt(299, 64), pt(304, 57), pt(317, 61)),
            (pt(305, 98), pt(320, 80), pt(335, 83)),
            (pt(308, 129), pt(338, 111), pt(353, 121)),
            (pt(302, 163), pt(347, 146), pt(366, 165)),
            (pt(286, 198), pt(344, 191), pt(369, 222)),
            (pt(257, 241), pt(328, 233), pt(356, 268)),
            (pt(231, 289), pt(309, 277), pt(345, 303)),
            (pt(212, 343), pt(299, 318), pt(345, 341)),
            (pt(229, 397), pt(309, 358), pt(357, 363)),
            (pt(261, 453), pt(331, 392), pt(373, 392)),
        ]
        let outer = {
            self.quadTo(311, 49, 335, 83)
            self.quadTo(337, 96, 353, 120)
            self.quadTo(354, 128, 366, 141)
            self.quadTo(365, 167, 373, 179)
            self.quadTo(362, 204, 369, 222)
            self.quadTo(353, 243, 356, 268)
            self.quadTo(342, 284, 345, 303)
            self.quadTo(334, 323, 345, 341)
            self.quadTo(357, 365, 389, 375)
            self.lineTo(288, 491)
            self.quadTo(271, 455, 261, 453)
            self.quadTo(258, 423, 229, 397)
            self.quadTo(237, 367, 212, 343)
            self.quadTo(238, 306, 231, 289)
            self.quadTo(254, 276, 257, 241)
            self.quadTo(286, 225, 286, 198)
            self.quadTo(302, 185, 302, 163)
            self.quadTo(314, 145, 308, 129)
            self.quadTo(313, 113, 305, 98)
            self.quadTo(308, 86, 283, 40)
        }
        inked(.silk, .plum, 2.6, 283, 40, outer)
        stencil(283, 40, outer) {
            shape(.shadow, 192, 361) {
                quadTo(261, 318, 299, 318)
                lineTo(286, 331)
                lineTo(213, 367)
            }
            shape(.shadow, 225, 398) {
                lineTo(272, 374)
                quadTo(244, 423, 278, 430)
                quadTo(295, 426, 312, 399)
                quadTo(274, 443, 302, 457)
                lineTo(275, 501)
            }
            shape(.periwinkle, 295, 55) {
                lineTo(319, 64)
                quadTo(306, 72, 307, 91)
            }
            path(.shadow, 1.5, 305, 57) {
                cubicTo(338, 93, 363, 134, 344, 191)
                cubicTo(334, 238, 299, 275, 299, 318)
                quadTo(304, 363, 331, 392)
            }
            for (i, band) in plates.enumerated() {
                let (left, middle, right) = band
                let n = Double(i)
                let center = left.to(middle, 0.68) - pt(-0.34 * n, 5.6 + n * 1.62)
                let join = middle.to(right, 0.56) - pt(-4, 3 + n * 0.32)
                let seam = {
                    self.quadTo(center, middle)
                    self.quadTo(join, right)
                }
                path(.ice, 3.3, left) { place(0, 2.34) { seam() } }
                path(.plum, 1.66 + n * 0.11, left, seam)
                let w = 1.31 + n * 0.61
                place(middle, (middle.x - 320) / 70) {
                    shape(.shadow, -1, -1.6 * w) {
                        quadTo(0, -0.5 * w, w, 0)
                        quadTo(-0.33 * w, 0, 0, w * 1.6)
                        quadTo(-0.16 * w, 0, -w, 0)
                        quadTo(0, 0, -1, -1.6 * w)
                    }
                }
            }
        }
    }

    func fringeAndHorns(_ p: Pose, _ k: Portrait) {
        let far = k(305, 418, 285, 404)
        camera(pt(305, 418), far, 1 - 0.155 * k.travel, -0.061 * k.travel) {
            crest()
        }
        let near = k(777, 418, 675, 406)
        place(near, 0.188 * k.travel, 1 + 0.064 * k.travel) {
            mirror()
            place(-305, -418) { crest() }
        }
        let tip = pt(7.7 * p.curl, -1.7 * p.sway)
        let root = k(531, 246, 439, 261)
        let draft = pt(9 * p.sway + 3 * p.curl, -4 * p.air)
        let long = pt(12 * p.sway + 16 * p.air, -8 * p.curl)

        // Each stroke ends at its own weightless tip. The inner bangs have
        // less freedom than the strands that pass in front of the horns.
        inked(.silk, .plum, 2, root) {
            cubicTo(k(471, 183, 370, 210), k(393, 240, 301, 334), k(350, 301, 252, 399))
            quadTo(k(339, 317, 197, 468), k(345, 337, 186, 539) + long)
            quadTo(k(340, 348, 228, 449), k(353, 356, 266, 419))
            cubicTo(k(292, 457, 222, 470), k(280, 503, 196, 556) + draft, k(181, 549, 158, 579) + long)
            quadTo(k(323, 481, 221, 496) + draft, k(378, 391, 293, 402))
            quadTo(k(259, 532, 195, 517), k(345, 697, 300, 654) + long)
            quadTo(k(344, 609, 284, 590) + long, k(358, 537, 297, 523))
            cubicTo(k(351, 613, 283, 596), k(391, 695, 307, 679) + draft, k(458, 711, 374, 700) + draft)
            quadTo(k(415, 687, 333, 681) + draft, k(392, 645, 310, 630) + draft)
            quadTo(k(422, 682, 338, 674) + draft, k(470, 680, 377, 670) + draft)
            quadTo(k(426, 670, 338, 667) + draft, k(389, 607, 310, 600) + draft)
            quadTo(k(415, 641, 334, 649) + draft, k(456, 645, 371, 647) + draft)
            quadTo(k(415, 634, 329, 635), k(397, 552, 310, 555))
            quadTo(k(412, 518, 310, 564), k(429, 459, 329, 450))
            quadTo(k(416, 536, 324, 550), k(452, 579, 362, 586) + tip)
            quadTo(k(432, 552, 337, 544), k(460, 442, 333, 489))
            quadTo(k(469, 544, 347, 567), k(502, 577, 397, 588) + tip)
            quadTo(k(482, 544, 370, 565), k(478, 493, 357, 531))
            quadTo(k(497, 572, 378, 585), k(566, 613, 438, 601) + tip)
            quadTo(k(548, 600, 416, 592), k(532, 566, 392, 547))
            quadTo(k(558, 599, 421, 588), k(595, 603, 459, 590) + tip)
            quadTo(k(573, 588, 437, 581), k(565, 573, 427, 562) + tip)
            quadTo(k(587, 539, 440, 536), k(582, 443, 440, 476))
            quadTo(k(598, 509, 443, 506), k(580, 563, 430, 566) + tip)
            quadTo(k(607, 525, 452, 534), k(600, 444, 455, 438))
            quadTo(k(623, 519, 475, 499), k(664, 565, 515, 544) + tip)
            quadTo(k(634, 520, 488, 501), k(621, 459, 474, 454))
            quadTo(k(650, 535, 500, 512), k(694, 555, 547, 521) + tip)
            cubicTo(k(711, 591, 572, 571), k(688, 624, 544, 605), k(639, 642, 506, 620) + draft)
            quadTo(k(676, 640, 541, 617) + draft, k(703, 590, 573, 573) + draft)
            quadTo(k(679, 656, 553, 636) + draft, k(632, 675, 507, 654) + draft)
            quadTo(k(676, 675, 559, 655) + draft, k(712, 626, 586, 598) + draft)
            quadTo(k(742, 580, 614, 555), k(755, 515, 630, 478))
            quadTo(k(760, 430, 631, 404), k(707, 376, 596, 366))
            quadTo(k(730, 386, 619, 368), k(725, 357, 626, 353))
            quadTo(k(685, 311, 544, 299), k(604, 277, 501, 265))
            quadTo(k(558, 238, 464, 247), root)
        }
        eyes(p, k, tips: true)

        // Shadow planes break at the part, leaving a band of untouched paper.
        shape(.shadow, k(344, 337, 205, 512) + long) {
            quadTo(k(362, 288, 284, 369), k(422, 260, 349, 312))
            quadTo(k(395, 274, 280, 386), k(351, 349, 212, 522) + long)
        }
        shape(.shadow, k(360, 361, 265, 417)) {
            cubicTo(k(424, 269, 317, 333), k(505, 204, 402, 208), k(530, 272, 426, 282))
            quadTo(k(481, 208, 385, 234), k(360, 361, 265, 417))
        }
        shape(.shadow, k(387, 518, 305, 532)) {
            cubicTo(k(392, 375, 315, 376), k(478, 210, 396, 234), k(531, 284, 421, 296))
            cubicTo(k(478, 254, 393, 272), k(399, 369, 321, 363), k(387, 518, 305, 532))
        }
        shape(.shadow, k(442, 404, 356, 363)) {
            quadTo(k(479, 305, 382, 308), k(510, 287, 409, 297))
            lineTo(k(483, 331, 384, 323))
        }
        shape(.shadow, k(535, 266, 431, 282)) {
            quadTo(k(568, 184, 445, 236), k(730, 361, 602, 364))
            quadTo(k(585, 207, 478, 266), k(535, 266, 431, 282))
        }
        shape(.shadow, k(536, 285, 427, 299)) {
            quadTo(k(581, 204, 466, 242), k(693, 531, 554, 509))
            quadTo(k(612, 262, 472, 310), k(536, 285, 427, 299))
        }
        shape(.shadow, k(693, 558, 548, 522) + tip) {
            quadTo(k(685, 483, 532, 443), k(634, 384, 485, 359))
            quadTo(k(697, 474, 549, 439), k(693, 558, 548, 522) + tip)
        }
        shape(.shadow, k(539, 294, 424, 308)) {
            quadTo(k(558, 288, 434, 298), k(587, 364, 442, 368))
        }
        shape(.shadow, k(516, 386, 391, 408)) {
            quadTo(k(505, 288, 395, 277), k(537, 293, 422, 307))
            quadTo(k(523, 305, 398, 331), k(516, 386, 391, 408))
        }
        shape(.shadow, k(521, 449, 382, 427)) {
            quadTo(k(547, 505, 392, 525), k(565, 571, 428, 562) + tip)
            quadTo(k(542, 553, 403, 527), k(521, 449, 382, 427))
        }
        shape(.shadow, k(622, 279, 502, 293)) {
            quadTo(k(691, 317, 551, 320), k(726, 357, 610, 347))
            quadTo(k(725, 370, 613, 362), k(710, 376, 595, 366))
        }
        shape(.shadow, k(346, 455, 265, 475)) {
            quadTo(k(312, 594, 234, 584), k(343, 681, 288, 651) + long)
            quadTo(k(286, 582, 226, 577), k(346, 455, 265, 475))
        }
        path(.lead, 1.13, k(585, 367, 445, 374)) {
            quadTo(k(618, 522, 464, 485), k(580, 562, 430, 563) + tip)
        }
        path(.shadow, 1.6, k(475, 339, 360, 354)) { quadTo(k(455, 417, 331, 444), k(460, 464, 336, 478)) }
        path(.shadow, 1.5, k(485, 412, 348, 410)) {
            quadTo(k(486, 499, 347, 474), k(514, 542, 375, 528) + tip)
        }
        shape(.shadow, k(392, 437, 306, 470)) {
            quadTo(k(373, 581, 294, 601), k(406, 645, 319, 628) + draft)
            quadTo(k(381, 602, 302, 571), k(392, 437, 306, 470))
        }

        // This fine strand crosses two adjacent locks, never the pupil.
        shape(.silk, k(498, 351, 377, 354)) {
            quadTo(k(504, 492, 363, 489), k(619, 543, 468, 520) + tip)
            quadTo(k(535, 514, 364, 495), k(498, 351, 377, 354))
        }
        path(.lead, 1.33, k(501, 365, 377, 354)) {
            quadTo(k(513, 498, 366, 480), k(610, 539, 463, 519) + tip)
        }
        path(.shadow, 1.37, k(515, 357, 390, 398)) {
            quadTo(k(534, 498, 406, 477), k(613, 540, 466, 517) + tip)
        }
        let spring = pt(12 * p.curl, -7 * p.sway)
        place(root) {
            inked(.silk, .plum, 1.9, 0, 0) {
                cubicTo(pt(-212, -146) + spring, pt(60, -219) + spring, pt(89, -143) + spring)
                quadTo(pt(105, -110) + spring, pt(61, -95) + spring)
                cubicTo(pt(111, -122) + spring, pt(53, -177) + spring, pt(-10, -132) + spring)
                quadTo(pt(-71, -74) + spring, .zero)
            }
            shape(.shadow, -15 + spring.x, -128 + spring.y) {
                quadTo(pt(42, -181) + spring, pt(82, -148) + spring)
                quadTo(pt(47, -166) + spring, pt(-15, -128) + spring)
            }
            path(.ice, 1.3, -47, -141) { quadTo(pt(-10, -193) + spring, pt(42, -169) + spring) }
            shape(.ice, 0, 0) {
                cubicTo(pt(-73, -71), pt(33, -90), pt(104, -36) + spring)
                quadTo(pt(0, -100) + spring, pt(0, 0))
            }
        }
    }
}
