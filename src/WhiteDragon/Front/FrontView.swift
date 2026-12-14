import CoreGraphics

// All arm angles use a local, outward-pointing x-axis. During the
// offer, the elbow leads and the wrist rolls from the heart to the sky.
struct FrontArm {
    let shoulder, elbow, wrist: CGPoint
    let upper, lower, hand, roll: Double
    let offering: Bool

    init(_ p: Pose, _ side: Double, _ gather: Double) {
        let air = p.unfolding
        let turn = 0.036 * p.sway * side + 0.035 * sin(p.time * 3.09 + side)
        offering = gather > 0 || air > 0
        shoulder = pt(60 + 5 * air, 301 - 3 * p.reach - (6 + 3 * side) * air)
        let length: Double
        if offering {
            let beat = cos(p.time * 3.17 - 0.41)
            let trail = sin(p.time * 3.57 - 0.82)
            if side > 0 {
                let away = 1 - gather
                let reach = sat(away + 0.54 * p.elbowLag)

                // Turn the palm after the elbow clears the line of the face.
                roll = ease(0.14, 0.94, away + 0.58 * p.wristLag)
                let arc = 4 * reach * (1 - reach)
                upper = 1.316 - 1.628 * away + 0.14 * turn + air * (0.107 * beat - 0.07)
                lower = -2.091 + 1.57 * reach + 0.253 * arc + 0.34 * turn - 0.101 * air * trail
                length = 117 - 31 * arc + 6 * reach
                hand = lower - 0.45 * gather + 0.163 * roll + 0.217 * arc + 0.128 * air * trail
            } else {
                roll = 0.78 + 0.22 * air
                upper = 1.31 - 0.58 * air + 0.151 * beat * air + turn
                lower = 0.974 - 0.469 * air - (p.reach + p.elbowLag) * 0.109 + 0.089 * air * trail
                length = 127
                hand = 0.83 - 0.298 * air - 0.235 * air * beat + 0.083 * p.sway
            }
        } else {
            roll = 0
            upper = .pi / 2 - 0.18 - 1.11 * p.reach + turn
            lower = 1.025 - 1.296 * (p.reach + p.elbowLag) - 0.043 * p.curl * side
            length = 124
            hand = lower - .pi / 2 - 0.065 + 0.155 * p.reach + turn - 0.84 * p.wristLag
        }
        elbow = shoulder + dir(upper) * 141
        wrist = elbow + dir(lower) * length
    }
}

extension Canvas {
    func frontView(_ p: Pose, gather: Double = 0, underHands: () -> Void = {}) {
        let air = p.unfolding
        let stage = gather > 0 || air > 0
        let breath = 1.5 * sin(3.4 * p.time)
        let cant = air * (0.068 * cos(3.13 * p.time) + 0.059) - 0.021 * gather
        let waist = pt(0, 447)
        let chest = waist + pt(air * 3, breath - 4.3 * air)
        let right = FrontArm(p, -1, gather)
        let left = FrontArm(p, 1, gather)

        scope {
            context.setLineCap(.round)
            context.setLineJoin(.round)
            let w = 33 * p.sway + 154 * p.drift
            if stage {
                let joint = pt(304 + w * 0.57, 641 - air * 23 + 47 * p.curl)
                let tail = pt(429 + 43 * p.sway, 816 - 87 * air + 38 * p.curl)
                let push = pt(105, -64 + 19 * p.curl)
                scaledTail(42, taper: 0.31) { t in
                    if t < 0.547 {
                        return cubic(pt(3, 516), pt(76, 689), joint - push, joint, t / 0.547)
                    }
                    return cubic(joint, joint + push, tail + pt(81, -73), tail, (t - 0.547) / 0.453)
                }
            } else {
                let tip = pt(108 + w, 1035 + 14 * p.curl - 154 * p.drift)
                let turn = pt(282 + w, 924 - 91 * p.drift)
                scaledTail(42, taper: 0.24) { x in
                    if x < 0.66 {
                        return cubic(
                            pt(23, 517), pt(108, 670), pt(294 + w, 787 - 174 * p.drift), turn, x / 0.66)
                    }
                    return cubic(turn, turn + pt(-11, 107), tip + pt(76, 23), tip, (x - 0.66) / 0.34)
                }
            }

            for side in [-1.0, 1.0] {
                camera(waist, chest, 1, cant) {
                    if side < 0 { mirror() }

                    // Lift the far membrane clear of the streaming sleeve.
                    let high = max(0, side) * air

                    func sail(_ lag: Double) -> Double {
                        let phase = (p.time - lag) * 3.45 - 0.73 - side * 0.14
                        let beat = 0.23 + 0.193 * sin(phase) + 0.26 * max(0, side)
                        return mix(p.wings, beat, air)
                    }
                    let y = mix(1.13, 1.02, air)
                    let dip = side > 0 ? 95 * gather * (1 - gather) : 0
                    let anchor = mix(346 - 34 * p.wings, 318, air) + dip - 17 * high
                    place(-air * 26, anchor - 355 * y) {
                        context.scaleBy(x: 0.819 + 0.471 * air + 0.103 * high, y: y)
                        mantle(p, side, motion: sail)
                    }
                    if !stage { frontWaves(p, side) }
                }
            }

            if stage { camera(waist, chest, 1, cant) { sweptHair(p) } }
            if stage {
                camera(waist, chest, 1, cant) {
                    liftedSleeve(p, left, 1)
                    scope {
                        mirror()
                        liftedSleeve(p, right, -1)
                    }
                }
                liftedDress(p)
            } else {
                skirt(p)
            }
            camera(waist, chest, 1, cant) {
                for side in [-1.0, 1.0] {
                    scope {
                        if side < 0 { mirror() }
                        let arm = side > 0 ? left : right
                        if !stage { flounce(p, side, arm) }
                        frontShoulder(p, side, arm)
                    }
                }
                collar(p)
                girdle(p)
                camera(pt(0, 434), pt(0, 250), 0.43) { drawPortrait(p, portrait: false) }
            }
            underHands()
            camera(waist, chest, 1, cant) {
                for side in [-1.0, 1.0] {
                    scope {
                        if side < 0 { mirror() }
                        forearm(p, side > 0 ? left : right)
                    }
                }
            }
        }
    }

    private func frontWaves(_ p: Pose, _ side: Double) {
        let dx = side * (9 * p.turn + 17 * p.tilt)
        let wind = side * (12 * p.air + 23 * p.curl)
        let air = side * (24 * p.air + 32 * p.sway)
        let hem = air + 72 * p.reach + 18 * p.drift + 23 * p.curl * side
        let z = 66 * p.reach + 17 * p.drift
        let x0 = dx + 43.0
        let end = pt(133 + hem, 577 - z)

        inked(.periwinkle, .lead, 1.12, -1, 123) {
            quadTo(70 + dx, 127, 75 + dx, 208)
            cubicTo(84 + dx, 289, 164 + wind, 310, 104 + wind, 387)
            cubicTo(197 + air, 479 - z, 133 + hem, 492 - z, end.x, end.y)
            quadTo(54 + hem, 533 - z, 51, 462)
            lineTo(-7, 427)
        }
        for i in 0...4 {
            let u = Double(i)
            let v = sin(1.94 * u + 3.07 * p.time + side) * p.air
            let x = 71 + u * 12 + wind
            let y = 353 + 7 * v - 4 * u
            let wave = pt(x, y)
            let high = pt(83 + u * 19 + air, 456 - 6 * u - 0.68 * z)
            let low = pt(92 + u * 18 + hem + 15 * v, 523 - z + 23 * cos(u))
            let tip = low + pt(-23 + 17 * v, 57 - 4.91 * u)
            let width = 33 - 5 * u
            lock(
                pt(x0 + u * 2, 164), pt(x0 + 31 + 10 * u, 242), wave + pt(32, -39), wave,
                wave + pt(-37, 51), high - pt(12, 33), high + pt(5, 17), width,
                i % 2 == 0 ? .silk : .periwinkle, .ice, .shadow)
            lock(
                high - pt(9, 74), high + pt(49, 3), low + pt(-74, -2), low,
                low + pt(36, 18), tip + pt(45, -8), tip, width + 1, .silk, .ice, .periwinkle)
            if i == 3 {
                path(.lead, 0.92, 72 + dx, 247) {
                    cubicTo(167 + wind, 322, 45 + wind, 339, high.x + 20, high.y)
                    cubicTo(249 + air, 459 - z, 159 + hem, 508 - z, 178 + hem, 531 - z)
                }
            }
        }
    }

    private func collar(_ p: Pose) {
        for s in [-1.0, 1.0] {
            scope {
                if s < 0 { mirror() }
                inked(.skin, .plum, 1.12, -3, 220) {
                    lineTo(19, 224)
                    quadTo(12, 275, 46, 279)
                    lineTo(54, 281)
                    lineTo(43, 312)
                    lineTo(42, 384)
                    quadTo(31, 410, 69, 472)
                    quadTo(50, 442, 33, 474)
                    lineTo(-3, 457)
                }
                shape(.skin, 38, 282) {
                    quadTo(46, 280, 60, 282)
                    lineTo(58, 304)
                    lineTo(47, 312)
                    lineTo(26, 306)
                }
                shape(.flush, 13, 253) {
                    lineTo(40, 280)
                    quadTo(20, 279, 19, 287)
                    lineTo(8, 280)
                }
                shape(.flush, 34, 340) {
                    quadTo(43, 338, 63, 315)
                    lineTo(39, 367)
                    lineTo(53, 427)
                }
                let flex = 13 * p.unfolding
                path(.rose, 0.93, 58, 309 - flex) { quadTo(53, 314 - flex, 56, 320 - flex) }
            }
        }
        var front = p
        front.yaw *= 0.41
        front.reach = p.unfolding
        camera(pt(554, 580), pt(0, 204.35), 0.221) { frontSilk(front, Portrait(front)) }
    }

    private func girdle(_ p: Pose) {
        // A soft waist fold conceals the join between bodice and train.
        shape(.silk, -39, 466) {
            quadTo(0, 490, 39, 466)
            quadTo(50, 480, 63, 488)
            quadTo(45, 512, 15, 531)
            quadTo(-34, 507, -58, 485)
        }
        shape(.periwinkle, -44, 476) {
            quadTo(-5, 507, 44, 476)
            quadTo(5, 520, -44, 476)
        }
        shape(.ice, -46, 488) {
            quadTo(2, 528, 51, 483)
            quadTo(1, 547, -46, 488)
        }
        let u = 3 * p.sway
        let a = pt(-65, 485)
        let b = pt(23, 536 + u)
        let c = pt(93, 543 - u)
        path(.lead, 2.8, a) { quadTo(b, c) }
        beads(a, b, c, divisions: 41, includeEnds: true) { i, at in
            disc(at, 1.36, .ice)
            if i % 4 == 0 {
                disc(at, 2.34, .lead)
                disc(at, 1.61, .silk)
            }
        }
        path(.dusky, 1.51, 35, 472) { lineTo(38, 536) }
        path(.dusky, 1.4, 73, 484) { lineTo(85, 552) }
        for (x, y) in [(38.0, 490.0), (38, 531), (80, 531), (84, 555), (85, 581), (87, 605)] {
            crystal(x, y, 6, 9.8, .silk)
            crystal(x, y, 3, 4.4)
        }
        for (x, y, k) in [
            (-77.0, 489.0, 0.68), (-62, 493, 0.74), (39, 535 + u, 0.57), (62, 542, 0.6), (89, 610, 0.72),
            (93, 534, 0.63),
        ] {
            pendant(x, y, k, p.swing - 0.034 * x / 70)
        }
        clasp(-56, 482, 21, -0.32)
        clasp(73, 494, 20.6, 0.23)
    }
}
