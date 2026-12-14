import CoreGraphics

extension Canvas {
    func backView(_ p: Pose, wings: ((Double) -> Double)? = nil) {
        scope {
            context.setLineCap(.round)
            context.setLineJoin(.round)
            let y = p.breath - 9 * p.unfolding
            let waist = pt(0, 501)
            let thorax = waist + pt(7 * p.turn, y)
            let lean = p.tilt * 0.45

            for side in [-1.0, 1] {
                scope {
                    if side < 0 { mirror() }
                    camera(waist, pt(thorax.x * side, thorax.y), 1, lean * side) {
                        let root = pt(63, 355)
                        let spread = -0.154 * p.unfolding
                        camera(root, root, 1, spread) { mantle(p, side, motion: wings) }
                    }
                    longGown(p, side)
                }
            }
            camera(waist, thorax, 1, lean) {
                backBodice(p)
                for side in [-1.0, 1] {
                    scope {
                        if side < 0 { mirror() }
                        backArm(p, side)
                    }
                }
            }

            let a = p.time * 2.18
            let wave = 37 * sin(a) * p.air + 62 * p.unfolding
            let u = 56 * cos(a - 1.03) * p.air + 102 * p.drift + 63 * p.unfolding
            let root = pt(-3, 585)
            let knee = pt(64 + wave, 959 + 16 * p.sway)
            let tip = pt(246 + u, 1154 + 18 * p.sway - 87 * p.unfolding)
            let curl = pt(163 + u, 1165 + 24 * p.sway - 112 * p.unfolding - 14 * p.curl)
            scaledTail(47, taper: 0.16) { t in
                if t < 0.5 {
                    return cubic(root, pt(-16, 761), knee - pt(74, 111), knee, t * 2)
                } else if t < 0.81 {
                    return cubic(knee, knee + pt(67, 100.5), tip - pt(11, 93), tip, (t - 0.5) / 0.31)
                }
                return cubic(tip, tip + pt(8, 68), curl + pt(17, 55), curl, (t - 0.81) / 0.19)
            }
            camera(waist, thorax, 1, lean) {
                sash(p)
                camera(pt(0, 242), pt(0, 261.6), 1.081, 0.46 * p.tilt) { backCrown(p) }
            }
        }
    }

    // Keep the collar, shoulder blades and waist under the hair. The cutout
    // in the bodice and the silk around the tail are exposed by a crosswind.
    private func backBodice(_ p: Pose) {
        for side in [-1.0, 1] {
            scope {
                if side < 0 { mirror() }
                let x = 7 * p.turn * side
                inked(.skin, .plum, 1.32, -4, 230) {
                    lineTo(31 + x, 226)
                    quadTo(20 + x, 294, 89, 301)
                    quadTo(125, 315, 85, 402)
                    quadTo(74, 442, 82, 488)
                    lineTo(109, 525)
                    lineTo(-3, 520)
                }
                shape(.flush, 30 + x, 243) {
                    quadTo(33, 300, 90, 302)
                    quadTo(88, 310, 56, 312)
                }
                inked(.silk, .lead, 1.29, -5, 263) {
                    lineTo(37 + x, 254)
                    quadTo(36 + x, 284, 76, 300)
                    cubicTo(45, 338, 119, 370, 82, 439)
                    quadTo(30, 469, 39, 506)
                    quadTo(48, 468, 99, 474)
                    lineTo(119, 544)
                    quadTo(82, 566, 2, 559)
                    lineTo(-7, 556)
                }
                shape(.periwinkle, 74, 308) {
                    cubicTo(54, 357, 119, 361, 81, 434)
                    quadTo(49, 458, 37, 486)
                    quadTo(52, 438, 62, 434)
                    quadTo(86, 385, 74, 308)
                }
                path(.shadow, 1.12, 37 + x, 268) { quadTo(48, 301, 75, 306) }
                path(.shadow, 1.43, 96, 482) { quadTo(48, 483, 45, 516) }
                shape(.periwinkle, 98, 488) {
                    quadTo(62, 491, 50, 531)
                    lineTo(55, 514)
                    quadTo(56, 494, 98, 488)
                }
            }
        }
        shape(.silk, -8, 267) {
            lineTo(12, 266)
            lineTo(31, 547)
            lineTo(-34, 548)
        }
    }

    private func backArm(_ p: Pose, _ side: Double) {
        let rear = 0.63 - 0.054 * side + 0.27 * p.unfolding * side
        let top = pt(92 - 3.1 * side * p.turn, 321 - 8 * p.reach)
        let arm = -0.217 - rear * p.reach - 0.062 * p.sway * side
        let lift = p.reach + p.elbowLag
        let radial =
            -0.473 - (rear + 0.208) * lift + 0.087 * p.curl * side
            - 0.217 * p.unfolding * lift * side
        let elbow = top + pt(0, 166).rotated(arm)
        let wrist = elbow + pt(0, 136).rotated(radial)
        let drag = 19 * p.sway * side + 56 * side * p.drift + 91 * p.unfolding * side
        let fall = 0.94 - 0.22 * (p.reach + p.clothLag)

        func drape(_ x: Double, _ y: Double) -> CGPoint {
            let k = ease(0, 360, y)
            return elbow + pt(x - k * (97 * p.reach - drag) + k * 25 * p.curl * side, y * fall)
        }

        inked(.periwinkle, .lead, 1.6, drape(-39, -24)) {
            cubicTo(drape(58, 9), drape(10, 165), drape(49, 324))
            quadTo(drape(-4, 282), drape(-83, 360))
            quadTo(drape(-62, 147), drape(-39, -24))
        }
        shape(.shadow, drape(-9, 19)) {
            quadTo(drape(44, 76), drape(18, 240))
            quadTo(drape(-18, 114), drape(-9, 19))
        }
        inked(.silk, .lead, 1.36, drape(-44, -19)) {
            cubicTo(drape(9, 10), drape(-13, 183), drape(44, 314))
            cubicTo(drape(39, 280), drape(-19, 320), drape(-35, 348))
            quadTo(drape(-93, 251), drape(-57, 152))
            quadTo(drape(-89, 66), drape(-44, -19))
        }
        shape(.periwinkle, drape(-40, 6)) {
            cubicTo(drape(21, 76), drape(-89, 157), drape(-31, 346))
            lineTo(drape(-47, 231))
            quadTo(drape(-73, 144), drape(-40, 6))
        }
        shape(.ice, drape(-21, 66)) {
            quadTo(drape(-19, 153), drape(32, 290))
            quadTo(drape(-1, 292), drape(-21, 313))
            quadTo(drape(-30, 156), drape(-21, 66))
        }
        let rose = drape(-2, 259)
        clasp(rose.x, rose.y, 17, side * p.swing)
        let drop = drape(24, 302)
        pendant(drop.x, drop.y, 0.76, p.swing * side)

        place(elbow, radial) {
            inked(.skin, .plum, 1.3, -17, -11) {
                quadTo(-26, 22, -14, 89)
                quadTo(-11.7, 104, -11, 138)
                lineTo(11, 138)
                cubicTo(13, 87, 29, 13, 16, -7)
            }
            shape(.flush, -17, 2) {
                quadTo(-24, 11, -15, 80)
                quadTo(-10, 68, -8, 41)
                quadTo(5, 22, 20, 28)
            }
            shape(.glint, 8, 57) {
                quadTo(15, 42, 14, 21)
                quadTo(8, 22, 8, 57)
            }
        }

        // Let the palm trail the forearm, then settle under its own weight.
        let lag = p.elbowLag - p.wristLag
        let hand =
            radial + 0.116 + 0.86 * lag
            + 0.064 * p.sway * side + 0.11 * p.unfolding * (1 - 0.46 * side)
        place(wrist, hand, 0.955) {
            relaxedHand(p, curl: 0.35 + 0.11 * p.curl - 0.207 * p.unfolding, palm: true)
        }

        place(top, arm) {
            inked(.skin, .plum, 1.3, -27, 8) {
                cubicTo(-33, -25, 19, -38, 28, 1)
                quadTo(32, 22, 24, 90)
                lineTo(-24, 90)
                quadTo(-21, 53, -27, 8)
            }
            shape(.flush, -26, 9) {
                quadTo(-13, -20, 4, -21)
                quadTo(-17, -8, -18, 36)
                lineTo(-22, 69)
            }
            shape(.ice, 19, -6) {
                quadTo(19, 11, 26, 17)
                quadTo(26, -4, 19, -6)
            }
            inked(.shadow, .plum, 1.46, -40, 158) {
                quadTo(53, 147, 43, 200)
                quadTo(7, 169, -27, 201)
            }
            inked(.silk, .lead, 1.38, -26, 62) {
                quadTo(-40, 88, -66, 135)
                quadTo(-47, 144, -47, 200)
                quadTo(-88, 250, -26, 256)
                quadTo(-51, 229, -22, 204)
                cubicTo(5, 169, 21, 163, 44, 200)
                quadTo(26, 165, 55, 136)
                quadTo(36, 107, 27, 60)
            }
            shape(.periwinkle, -26, 68) {
                quadTo(-37, 153, -58, 136)
                quadTo(-36, 148, -47, 195)
                quadTo(-30, 168, -28, 184)
                lineTo(-22, 102)
            }
            shape(.periwinkle, 9, 81) {
                quadTo(45, 120, 49, 137)
                quadTo(25, 160, 27, 181)
                lineTo(5, 132)
                quadTo(18, 149, 9, 81)
            }
            shape(.ice, 4, 96) {
                quadTo(30, 179, -23, 197)
                quadTo(-3, 144, 4, 96)
            }
            inked(.silk, .plum, 1.47, -26, 42) {
                quadTo(-1, 27, 29, 41)
                lineTo(26, 68)
                quadTo(2, 59, -28, 71)
            }
            path(.shadow, 1.94, -25, 47) { quadTo(-2, 34, 28, 46) }
            path(.periwinkle, 2.3, -26, 65) { quadTo(-3, 53, 24, 63) }
            crystal(0, 50, 7.5, 11.7, .ice)
            crystal(0, 68, 5.3, 7.6, .silk)
            place(0, 72, -arm) { pendant(0, 0, 0.967, side * p.swing) }
        }
    }

    private func sash(_ p: Pose) {
        inked(.periwinkle, .lead, 1.61, -112, 541) {
            quadTo(-88, 603, -80, 674)
            quadTo(-6, 596, 85, 674)
            quadTo(77, 579, 111, 540)
            quadTo(0, 493, -112, 541)
        }
        shape(.shadow, -56, 647) {
            quadTo(0, 586, 54, 647)
            quadTo(-2, 621, -56, 647)
        }
        for s in [-1.0, 1] {
            scope {
                if s < 0 { mirror() }
                inked(.silk, .lead, 1.42, -9, 504) {
                    quadTo(70, 475, 102, 532)
                    quadTo(77, 581, 94, 739)
                    quadTo(62, 711, 60, 623)
                    quadTo(43, 572, -4, 589)
                }
                shape(.ice, 106, 539) {
                    quadTo(52, 550, 52, 581)
                    lineTo(61, 572)
                    quadTo(60, 604, 83, 700)
                }
                path(.shadow, 1.97, 81, 568) { quadTo(66, 613, 89, 685) }
                clasp(92, 584, 23.5, 0.23 * s)
                pendant(104, 605, 1.17, s * p.swing)
                pendant(81, 602, 0.82, s * p.swing + 0.16)
            }
        }
    }
}
