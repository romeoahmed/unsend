import CoreGraphics

extension Canvas {
    // The roots stay on the nape. Wind picks up the ends after the
    // shoulders turn, flattening the curls into long arcs to screen right.
    func sweptHair(_ p: Pose) {
        let free = p.unfolding
        let a = 0.23 + 0.77 * free
        let t = p.time * 3.13
        let dx = 14 * p.turn + 11 * p.tilt

        func at(_ x: Double, _ y: Double) -> CGPoint {
            let phase = t - 0.0057 * (x + y)
            let lift = ease(237, 566, y)
            let loose = min(1, 0.46 * lift + 0.92 * ease(81, 373, abs(x)))
            let sweep = x > 0 ? 1 - 0.627 * ease(74, 370, x) * (1 - a) : 1
            let tx = x * sweep + 19 * p.sway * lift + 43 * loose * sin(phase)
            let ty = y + (x > 0 ? 68 * (1 - a) * ease(61, 330, x) : 0)

            return pt(tx + dx * (1 - lift), ty + (43 * cos(phase) + 16 * p.curl) * loose)
        }

        let top = at(-51, 141)
        let mane = {
            self.quadTo(at(50, 114), at(70, 217))
            self.cubicTo(at(93, 347), at(142, 297), at(187, 363))
            self.cubicTo(at(215, 406), at(215, 456), at(266, 469))
            self.cubicTo(at(150, 492), at(148, 335), at(71, 394))
            self.quadTo(at(62, 393), at(44, 351))
            self.quadTo(at(-1, 357), at(-36, 384))
            self.quadTo(at(-87, 432), at(-116, 401))
            self.cubicTo(at(-175, 331), at(-30, 261), top)
        }
        inked(.periwinkle, .lead, 1.35, top, mane)
        stencil(top, mane) {
            shape(.shadow, at(-57, 236)) {
                cubicTo(at(-52, 411), at(147, 257), at(183, 469))
                quadTo(at(69, 366), at(37, 476))
                quadTo(at(18, 408), at(-133, 404))
            }
            shape(.dusky, at(68, 184)) {
                quadTo(at(45, 303), at(134, 412))
                cubicTo(at(47, 376), at(-24, 282), at(-66, 281))
            }
        }
        lock(
            at(-31, 158), at(-86, 280), at(-41, 294), at(-130, 368),
            at(-172, 403), at(-117, 441), at(-155, 479), 24, .silk, .ice, .periwinkle)
        lock(
            at(-55, 214), at(-159, 337), at(-31, 301), at(-120, 397),
            at(-138, 418), at(-182, 476), at(-223, 427), 16, .silk, .ice, .shadow)
        lock(
            at(-48, 246), at(-82, 338), at(-55, 359), at(-129, 392),
            at(-157, 404), at(-153, 511), at(-197, 472), 13, .periwinkle, .silk, .shadow)
        for i in 0..<4 {
            let h = Double(i)
            let z = 28 * sin(3.08 * p.time + 2.96 * h)
            let m = at(84 + h * 19, 305 + h * 37 + z)
            let e = at(141 + h * 24, 398 + h * 36 + z)
            let tip = at(196 + 53 * h, 431 + h * 26 + z)
            let ink: Ink = i.isMultiple(of: 2) ? .silk : .pearl
            lock(
                at(27 + 7 * h, 164), at(74 + h * 12, 221), m - pt(19, 94), m,
                m + pt(19, 69), e - pt(26, 121), e + pt(6, 8), 43 - 4 * h, ink, .ice, .shadow)
            lock(
                m - pt(9, 42), m + pt(3, 56), e - pt(20, 104), e,
                e + pt(16, 83), tip + pt(83, 31), tip, 32 - 2 * h, .silk, .ice, .periwinkle)
        }
        lock(
            at(52, 249), at(86, 317), at(85, 464), at(202, 428),
            at(292, 397), at(301, 549), at(197, 521), 31, .silk, .ice, .shadow)
        lock(
            at(216, 424), at(295, 423), at(296, 546), at(245, 570),
            at(219, 580), at(196, 544), at(208, 541), 18, .silk, .ice, .periwinkle)
        lock(
            at(31, 172), at(117, 237), at(67, 263), at(175, 245),
            at(258, 227), at(246, 296), at(299, 269), 12, .silk, .ice, .shadow)
        lock(
            at(55, 253), at(71, 371), at(12, 427), at(114, 421),
            at(211, 414), at(117, 570), at(217, 526), 29, .silk, .ice, .shadow)
        lock(
            at(46, 235), at(108, 335), at(-12, 387), at(111, 454),
            at(171, 486), at(146, 515), at(199, 552), 22, .silk, .ice, .periwinkle)
    }

    func longHair(_ p: Pose, _ k: Portrait) {
        let drag = pt(55 * p.air + 34 * p.sway, -16 * p.curl)
        let wake = pt(114 * p.air + 57 * p.curl, -43 * p.sway)
        let turn = k.travel
        shape(.lead, k(307, 365, 271, 435)) {
            quadTo(k(259, 723, 199, 644), k(179, 895, 176, 868) + drag)
            lineTo(pt(288, 1590) + wake)
            lineTo(pt(790, 1653) + wake)
            quadTo(pt(989, 1105) + wake, pt(871, 835) + drag)
            lineTo(k(807, 427, 747, 380))
        }
        for side in [-1.0, 1] {
            let right = side > 0
            let root = right ? k(759, 333, 679, 343) : k(295, 366, 275, 395)
            place(root, 0.015 * p.turn) {
                if !right { mirror() }
                let a = side * drag.x - (right ? 18 : 42)
                let b1 = side * wake.x - (right ? 50 : 70)
                let w = right ? 83 * turn : -18 * turn
                let point = pt(288 + w + a, 371 - p.sway * 27)
                let end = pt(246 + w + b1, 1000 - p.curl * 36)

                shape(.shadow, -75, 39) {
                    quadTo(68, 1, 114, 254)
                    cubicTo(123, 415, 274 + w + a, 482, 234 + w + a, 612)
                    cubicTo(288 + w + a, 785, 288 + w + b1, 859, end.x - 12, end.y + 41)
                    cubicTo(231 + b1, 1171, 352 + b1, 1388, 378 + b1, 1451)
                    quadTo(-51 + b1, 1347, -129 + a, 598)
                }
                shape(.silk, -53, 40) {
                    cubicTo(89, 73, 103, 202, 111, 306)
                    quadTo(93, 239, 55, 194)
                    quadTo(53, 339, point.x - 56, point.y + 37)
                    quadTo(158 + a, 385, 114, 347)
                    cubicTo(136, 454, 332 + w + a, 458, 288 + w + a, 676)
                    quadTo(330 + w + b1, 780, end.x + 38, end.y - 138)
                    quadTo(331 + w + b1, 765, 219 + w + a, 648)
                    quadTo(305 + w + a, 746, end.x - 103, end.y + 26)
                    quadTo(252 + a, 725, 58, 553)
                    quadTo(91, 621, 138, 810)
                    quadTo(31, 661, -36, 479)
                }
                shape(.shadow, -2, 55) {
                    quadTo(68, 145, 80, 305)
                    lineTo(54, 214)
                    quadTo(65, 343, point.x - 61, point.y + 37)
                    quadTo(40 + a, 356, 6, 181)
                }
                shape(.shadow, 89, 359) {
                    quadTo(142 + a, 474, 290 + w + a, 619)
                    quadTo(296 + w + a, 574, 157 + a, 501)
                    quadTo(225 + a, 566, end.x + 32, end.y - 148)
                    quadTo(214 + a, 627, 51, 478)
                    quadTo(71, 544, 120, 577)
                    quadTo(-32, 480, -24, 300)
                    quadTo(57, 437, 145, 471)
                    quadTo(102, 431, 89, 359)
                }
                shape(.dusky, -32, 283) {
                    cubicTo(-37, 428, -17, 548, 58 + a * 0.42, 593)
                    quadTo(21, 539, 13, 491)
                    quadTo(63, 571, 126 + a * 0.49, 605)
                    quadTo(6, 468, -32, 283)
                }
                shape(.ice, -27, 247) {
                    quadTo(45, 483, 143 + a, 550)
                    quadTo(66, 514, 34, 442)
                }
                shape(.ice, 114, 334) {
                    cubicTo(172, 455, 319 + w + a, 441, 325 + w + a, 567)
                    quadTo(296 + w + a, 495, 219 + w + a, 471)
                    quadTo(145, 420, 114, 334)
                }
                shape(.silk, 55, 189) {
                    cubicTo(58, 373, point.x - 41, point.y + 99, point.x, point.y)
                    cubicTo(point.x - 19, point.y + 116, 82, point.y + 98, 55, 189)
                }
                shape(.silk, 148, 421) {
                    cubicTo(281 + a, 472, 407 + w + a, 496, 278 + w + a, 636)
                    cubicTo(354 + w + a, 509, 245 + w + a, 438, 148, 421)
                }
                shape(.ice, 224 + w + a, 537) {
                    cubicTo(346 + w + a, 606, end.x + 173, end.y + 18, end.x - 49, end.y + 9)
                    cubicTo(end.x + 155, end.y + 7, 306 + w + a, 638, 224 + w + a, 537)
                }
                shape(.shadow, 41, 59) {
                    cubicTo(135, 161, 88, 177, 172 + w + a, 247)
                    cubicTo(247 + w + a, 304, 203 + w + a, 402, 139 + a, 452)
                    cubicTo(320 + w + a, 398, 183 + w + a, 253, 167 + w + a, 234)
                }
                path(.ice, 2.1, 40, 73) { cubicTo(146, 162, 78, 178, 168 + w + a, 240) }
                path(.shadow, 2.5, 38, 433) { quadTo(111 + a, 571, 218 + w + a, 603) }
                path(.ice, 1.67, 52, 118) { quadTo(100, 169, 110, 266) }
            }
        }
    }

    // Two short arcs framing the ears blow independently of the long waves.
    func fallingLocks(_ p: Pose, _ k: Portrait, portrait: Bool, roll: Double) {
        let air = p.air
        let first = pt(9 * p.sway, -5 * p.curl)
        let second = pt(33 * air + 22 * p.curl, 9 * p.sway)
        shape(.silk, k(371, 386, 303, 384)) {
            cubicTo(k(279, 536, 265, 457), k(128, 529, 174, 511) + first, k(130, 638, 147, 650) + second)
            quadTo(k(131, 679, 149, 694) + second, k(174, 676, 190, 689) + second)
            cubicTo(
                k(72, 674, 94, 683) + second, k(172, 555, 196, 521) + first, k(278, 502, 242, 484) + first)
            quadTo(k(364, 465, 280, 424), k(371, 386, 303, 384))
        }

        // A single curve carries both the light ribbon and its dark edge.
        // The loose ends clear the cheek even when the far ear recedes.
        func wisp(_ root: CGPoint, _ a: CGPoint, _ b: CGPoint, _ end: CGPoint, _ width: Double) {
            let top = a + first
            let low = b + second
            let tip = end + second
            shape(.silk, root) {
                self.cubicTo(top, low, tip)
                self.cubicTo(low + pt(width, -2), top + pt(0.57 * width, 2), root)
            }
            path(.lead, 1.61, root) { self.cubicTo(top, low, tip) }
        }
        wisp(k(373, 395, 286, 420), k(294, 514, 203, 500), k(114, 778, 127, 685), k(261, 826, 250, 727), 38)
        wisp(k(367, 446, 290, 461), k(290, 552, 251, 535), k(214, 745, 179, 682), k(335, 758, 286, 705), 26)
        shape(.silk, k(728, 396, 615, 404)) {
            cubicTo(k(748, 560, 613, 564), k(771, 719, 691, 690) + second, k(674, 823, 606, 774) + second)
            quadTo(k(763, 756, 697, 666) + second, k(743, 581, 640, 542) + first)
            quadTo(k(755, 635, 628, 615) + first, k(654, 710, 548, 684) + first)
            quadTo(k(702, 659, 586, 637) + first, k(716, 580, 599, 531) + first)
        }
        shape(.silk, k(814, 483, 722, 453)) {
            cubicTo(k(861, 596, 785, 519), k(1012, 662, 864, 528) + second, k(953, 750, 921, 557) + second)
            cubicTo(
                k(986, 658, 867, 531) + second, k(871, 593, 752, 588) + second, k(809, 536, 711, 483) + first)
        }
        for s in [-1.0, 1.0] {
            let near = s > 0
            let start = near ? k(744, 507, 603, 448) : k(348, 512, 289, 500)
            let drift = (second.x + 370 * roll) * s * (near ? 1 : 0.86)
            place(start, 0.042 * p.sway, near ? 1 : 0.95) {
                if !near { mirror() }
                let turn = k.travel * (near ? 79 : -1)
                let lift = portrait ? p.reach * (near ? 47 : 19) : 55 * p.unfolding
                let curl = -47.0 + turn + 0.66 * drift
                let sweep = 58 + drift + 0.8 * turn
                let root = pt(-14, 0)
                let end = pt(29 + 1.16 * drift + 12 * p.sway + 0.82 * turn, 822 - lift)

                // The exposed side of the cheek is left bare. The curl
                // passes behind the ear and comes forward over the collar.
                inked(.silk, .plum, 2.1, root) {
                    cubicTo(pt(35, 219), pt(curl - 109, 298 - lift), pt(curl + 36, 452 - lift))
                    quadTo(pt(curl + 57, 481 - lift), pt(sweep - 14, 529 - lift))
                    cubicTo(pt(sweep + 100, 672 - lift), pt(end.x - 67, 781 - lift), end)
                    cubicTo(
                        pt(end.x - 28, 790 - lift), pt(sweep + 125, 656 - lift), pt(sweep + 48, 549 - lift))
                    cubicTo(pt(sweep + 19, 501 - lift), pt(curl + 17, 430 - lift), pt(curl + 32, 303 - lift))
                    quadTo(pt(15 + drift * 0.48, 196), pt(5, 13))
                }
                shape(.shadow, -2, 20) {
                    quadTo(6, 124, curl + 6, 202)
                    quadTo(curl - 35, 277, curl - 20, 335 - lift)
                    cubicTo(curl + 9, 241 - lift, 15, 174, 5, 33)
                }
                shape(.shadow, curl - 11, 349 - lift) {
                    cubicTo(curl + 7, 469 - lift, sweep + 21, 455 - lift, sweep + 40, 567 - lift)
                    quadTo(sweep, 522 - lift, curl + 46, 479 - lift)
                    quadTo(curl + 2, 431 - lift, curl - 11, 349 - lift)
                }
                shape(.shadow, sweep + 39, 562 - lift) {
                    quadTo(sweep + 92, 634 - lift, sweep + 29, 722 - lift)
                    quadTo(sweep + 67, 664 - lift, sweep + 39, 562 - lift)
                }

                // Both sides of the flyaway grow out of the same lock. A
                // loose line here would run over the neck during the turn.
                shape(.silk, curl - 18, 284 - lift) {
                    cubicTo(curl - 42, 387 - lift, curl - 9, 491 - lift, sweep - 17, 529 - lift)
                    cubicTo(curl - 1, 484 - lift, curl - 30, 400 - lift, curl - 18, 284 - lift)
                }
                path(.ice, 2.48, -4, 133) {
                    quadTo(14, 245, curl + 21, 351 - lift)
                }
            }
        }
    }
}
