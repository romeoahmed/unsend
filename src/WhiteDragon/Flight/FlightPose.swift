import CoreGraphics

// Flight has its own side elevation. The chest rocks around the hip seam.
// The head can look along the track while the wings and legs finish a stroke.
struct FlightPose {
    let beat: WingBeat
    let waist = pt(388, 417)
    let neck = pt(163, 318)
    let faceSize = 0.683
    let pitch: Double
    let shoulder, elbow, wrist: CGPoint
    let upper, lower, hand: Double
    let knee, ankle, farKnee, farAnkle: CGPoint

    init(_ p: Pose, _ beat: WingBeat) {
        self.beat = beat
        pitch = 0.214 * (beat.lift(0.063) - 0.51) - 0.027 * p.sway
        shoulder = pt(260 + 4 * beat.recoil, 337 - 6 * beat.lift(0.031))
        upper = 0.043 + 0.148 * beat.lift(0.089) - 0.123 * p.reach - 0.41 * pitch
        lower = 0.117 - 0.206 * beat.lift(0.183) - 0.16 * (p.reach + p.elbowLag) - 0.343 * pitch
        elbow = shoulder + dir(upper) * 157
        wrist = elbow + dir(lower) * 146
        hand = 0.143 - 0.185 * beat.lift(0.262) - 0.248 * (p.reach + p.wristLag) - 0.784 * pitch

        let fold = beat.lift(0.283)
        let follow = beat.lift(0.402)
        let hip = pt(479, 437)
        knee = hip + dir(1.488 + 0.573 * fold) * (181 - 22 * fold)
        ankle = knee + dir(-0.487 + 0.505 * follow) * (209 + 21 * follow)
        farKnee = hip + dir(0.334 + 0.134 * beat.lift(0.127)) * 257
        farAnkle = farKnee + dir(0.202 + 0.169 * beat.lift(0.25)) * 269
    }

    func face(_ q: CGPoint, _ p: Pose) -> CGPoint {
        let at = neck + (q - profileNeckPivot).rotated(p.tilt) * faceSize
        return waist + (at - waist).rotated(pitch)
    }
}

extension Canvas {
    func glide(_ p: Pose, _ flight: FlightPose) {
        scope {
            context.setLineJoin(.round)
            context.setLineCap(.round)
            let beat = flight.beat
            let hinge = flight.waist
            camera(hinge, hinge, 1, flight.pitch) {
                soaringWing(beat, p, far: true)
                soaringWing(beat, p, far: false)
            }
            airborneTrain(p, flight)
            camera(hinge, hinge, 1, flight.pitch) {
                flyingHair(p, flight)
                camera(profileNeckPivot, flight.neck, flight.faceSize) { sideMane(p, streaming: true) }
                flightCollar(p, flight)
                camera(profileNeckPivot, flight.neck, flight.faceSize) {
                    profileHead(p, includeBackHair: false, streaming: true)
                }
                flightArm(p, flight)
            }
        }
    }

    private func flightCollar(_ p: Pose, _ f: FlightPose) {
        let nape = f.neck + pt(45, -48).rotated(p.tilt)
        let under = f.neck + pt(-12, -18).rotated(p.tilt)
        let shoulder = f.shoulder
        let join = f.waist + pt(31, 15).rotated(-f.pitch)

        inked(.skin, .plum, 1.39, under) {
            quadTo(pt(156, 326), pt(186, 354))
            quadTo(219, 387, 275, 396)
            quadTo(304, 383, 321, 367)
            quadTo(293, 319, 261, 315)
            quadTo(pt(216, 315), nape)
        }
        shape(.rose, under) {
            quadTo(172, 329, 199, 329)
            quadTo(193, 303, 219, 303)
            lineTo(nape)
        }
        shape(.flush, 203, 319) {
            quadTo(215, 368, 259, 373)
            quadTo(226, 353, 228, 317)
        }
        shape(.flush, shoulder + pt(5, -8)) {
            quadTo(271, 377, 298, 372)
            quadTo(343, 388, 323, 321)
        }

        // The lining continues from under the arm to the hip, behind
        // the cutout. Keep the back edge continuous even at full lift.
        inked(.shadow, .lead, 1.33, 281, 341) {
            quadTo(333, 348, 393, 371)
            quadTo(pt(427, 402), join + pt(38, -20))
            quadTo(355, 429, 291, 392)
        }
        shape(.periwinkle, 316, 360) {
            quadTo(325, 386, 383, 401)
            quadTo(377, 389, 316, 360)
        }
        shape(.skin, 310, 378) {
            quadTo(338, 407, 392, 399)
            quadTo(361, 426, 329, 420)
        }
        let edge = {
            self.quadTo(185, 377, 188, 409)
            self.cubicTo(191, 452, 218, 462, 251, 449)
            self.quadTo(282, 459, 332, 479)
            self.quadTo(pt(360, 492), join + pt(-18, 72))
            self.quadTo(pt(403, 423), join + pt(35, -20))
            self.cubicTo(371, 406, 332, 399, 302, 353)
            self.quadTo(283, 398, 234, 362)
            self.quadTo(213, 340, 222, 316)
            self.quadTo(189, 311, 184, 349)
        }
        inked(.silk, .lead, 1.68, 184, 349, edge)
        stencil(184, 349, edge) {
            shape(.ice, 194, 374) {
                quadTo(204, 437, 241, 424)
                quadTo(207, 400, 217, 370)
            }
            shape(.periwinkle, 182, 419) {
                quadTo(252, 467, 278, 391)
                quadTo(274, 432, 301, 424)
                quadTo(329, 448, 388, 423)
                quadTo(330, 460, 294, 439)
                quadTo(354, 473, 429, 472)
                lineTo(452, 526)
                lineTo(193, 465)
            }
            shape(.shadow, 238, 453) {
                quadTo(269, 440, 275, 418)
                quadTo(277, 465, 366, 483)
                quadTo(297, 472, 238, 453)
            }
            shape(.ice, 308, 427) {
                quadTo(380, 460, 402, 420)
                quadTo(331, 441, 308, 427)
            }
            shape(.periwinkle, 331, 407) {
                quadTo(369, 421, 411, 402)
                quadTo(382, 432, 403, 512)
                quadTo(365, 420, 331, 407)
            }
            shape(.ice, 355, 430) {
                quadTo(395, 434, 395, 489)
                quadTo(385, 448, 355, 430)
            }
            shape(.periwinkle, 270, 413) {
                quadTo(298, 391, 299, 377)
                quadTo(303, 426, 328, 429)
                quadTo(289, 431, 270, 413)
            }
            path(.shadow, 1.03, 189, 357) { quadTo(219, 365, 247, 376) }
            path(.ice, 2.44, 262, 432) { quadTo(308, 438, 363, 470) }
        }

        // The collar goes around the neck under the earring, with the
        // upper edge following the jaw and the lower edge meeting the silk.
        inked(.ice, .lead, 1.31, 167, 335) {
            quadTo(172, 309, 201, 297)
            quadTo(211, 309, 226, 313)
            quadTo(198, 329, 191, 356)
        }
        shape(.periwinkle, 171, 333) {
            quadTo(182, 314, 201, 312)
            quadTo(177, 331, 191, 351)
        }
        path(.shadow, 1.76, 178, 341) { quadTo(188, 315, 214, 308) }
        crystal(190, 357, 7, 11, .silk)
        let a = pt(196, 365)
        let b = pt(209, 433)
        let c = pt(304, 443)
        let d = pt(354, 472)

        for s in [-1.0, 1] {
            var chain = [CGPoint]()
            for i in 0...24 {
                let t = Double(i) / 24
                let center = cubic(a, b, c, d, t)
                let v = cubic(a, b, c, d, t + 0.001) - center
                let r = atan2(v.y, v.x)
                let knot = center + pt(0, s * (4 + 4.4 * sin(t * .pi))).rotated(r)
                chain.append(knot)
                if s < 0, i % 4 == 2 {
                    place(center, r) { crystal(0, 0, 7.8, 8.8, .silk) }
                }
            }
            strip(chain, 1.1, .lead)
            for (i, q) in chain.enumerated() where i % 2 == 0 {
                disc(q, 2.34, .plum)
                disc(q, 1.4, .glint)
            }
        }
        crystal(d.x + 2, d.y + 2, 5.8, 8.2, .ice)
    }

    private func flightArm(_ p: Pose, _ f: FlightPose) {
        let beat = f.beat
        let a = f.shoulder
        let e = f.elbow
        let w = f.wrist
        let wave = beat.lift(0.232)
        let tail = beat.lift(0.355)

        // Cloth is sewn around the arm at x=0. The trailing edge is free
        // to open below the wrist on the follow-through.
        func hem(_ x: Double, _ y: Double) -> CGPoint {
            let back = ease(8, 264, x)
            let wind = back * (26 * (wave - 0.43) + 14 * p.sway)
            return a
                + pt(63 + x * 0.832 + wind * 0.37, y * 0.885 + back * (4 + 9 * tail + 4 * p.curl)).rotated(
                    f.upper + 0.38 * (f.lower - f.upper))
        }
        let lining = {
            self.quadTo(hem(104, -10), hem(171, -43))
            self.cubicTo(hem(218, -69), hem(235, 13), hem(275, 10))
            self.quadTo(hem(251, 45), hem(274, 55))
            self.cubicTo(hem(307, 70), hem(258, 141), hem(237, 127))
            self.quadTo(hem(185, 89), hem(140, 89))
            self.quadTo(hem(61, 84), hem(0, 14))
        }
        inked(.shadow, .lead, 1.27, hem(0, -14), lining)
        shape(.periwinkle, hem(102, -17)) {
            quadTo(hem(167, -27), hem(187, -34))
            quadTo(hem(249, 25), hem(255, 21))
            quadTo(hem(228, 31), hem(168, 20))
        }
        place(e, f.lower) {
            inked(.skin, .plum, 1.43, -21, -19) {
                quadTo(4, -20, 57, -17)
                quadTo(128, -7, 147, -10)
                lineTo(147, 11)
                cubicTo(112, 9, 41, 24, -5, 20)
            }
            shape(.flush, 8, 9) {
                quadTo(92, 10, 123, 4)
                lineTo(145, 9)
                quadTo(69, 19, 8, 17)
            }
            shape(.ice, 37, -15) {
                quadTo(67, -16, 110, -8)
                quadTo(71, -10, 37, -15)
            }
        }
        place(w, f.hand, 0.972) {
            let turn = ease(0.22, 0.798, p.reach + p.wristLag)
            unfurl(0.072 + 0.924 * turn, p.sway)
        }
        place(a, f.upper) {
            shape(.skin, -34, -5) {
                cubicTo(-20, -29, 21, -38, 71, -19)
                lineTo(74, 18)
                quadTo(11, 16, 5, 30)
                quadTo(-9, 36, 7, 34)
                quadTo(-33, 40, -34, -5)
            }
            path(.plum, 1.41, -34, -5) { cubicTo(-20, -29, 21, -38, 71, -19) }
            path(.plum, 1.35, 74, 18) {
                quadTo(15, 16, 6, 27)
                quadTo(3, 30, 6, 33)
            }
            shape(.flush, 6, 28) {
                quadTo(33, 6, 69, 14)
                quadTo(22, 19, 6, 28)
            }
            shape(.ice, -25, -6) {
                quadTo(3, -31, 22, -23)
                quadTo(-9, -20, -25, -6)
            }
        }
        let start = hem(0, -23)
        let edge = {
            self.cubicTo(hem(84, -30), hem(121, -88), hem(212, -48))
            self.quadTo(hem(188, -44), hem(177, -15))
            self.cubicTo(hem(111, -49), hem(138, 23), hem(184, 27))
            self.cubicTo(hem(217, 42), hem(275, 15), hem(279, 87))
            self.quadTo(hem(244, 69), hem(239, 100))
            self.quadTo(hem(227, 118), hem(207, 89))
            self.quadTo(hem(178, 67), hem(159, 82))
            self.quadTo(hem(54, 57), hem(0, 15))
        }
        inked(.silk, .lead, 1.38, start, edge)
        stencil(start, edge) {
            shape(.periwinkle, hem(17, -8)) {
                quadTo(hem(91, 5), hem(163, -39))
                quadTo(hem(117, 2), hem(181, 57))
                quadTo(hem(205, 76), hem(270, 72))
                quadTo(hem(259, 117), hem(178, 103))
                quadTo(hem(134, 64), hem(17, -8))
            }
            shape(.shadow, hem(124, 42)) {
                quadTo(hem(161, 27), hem(184, 62))
                quadTo(hem(196, 78), hem(214, 105))
                quadTo(hem(153, 85), hem(124, 42))
            }
            shape(.ice, hem(37, 0)) {
                quadTo(hem(87, 21), hem(112, -2))
                quadTo(hem(107, 34), hem(37, 0))
            }
            shape(.ice, hem(161, 9)) {
                quadTo(hem(221, 68), hem(254, 64))
                quadTo(hem(252, 19), hem(161, 9))
            }
        }
        path(.dusky, 1.21, hem(124, 63)) { quadTo(hem(140, 13), hem(184, 27)) }
        path(.shadow, 1.33, hem(207, 89)) { quadTo(hem(191, 63), hem(196, 43)) }
        place(a, f.upper) {
            inked(.periwinkle, .lead, 1.29, 48, -26) {
                quadTo(41, -8, 49, 23)
                lineTo(80, 20)
                quadTo(71, -2, 82, -23)
            }
            shape(.ice, 49, -22) {
                lineTo(75, -21)
                quadTo(69, -17, 71, 8)
                quadTo(49, 2, 49, -22)
            }
            crystal(60, -4, 11, 10, .silk)
            crystal(76, 0, 6, 7)
            place(76, 6, -f.upper - f.pitch) { pendant(0, 0, 1.1, -0.344 + 0.073 * p.sway - 0.297 * tail) }
        }
    }
}
