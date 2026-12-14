import CoreGraphics

extension Canvas {
    // A travelling wave runs from the nape through each lock. All the
    // controls of the highlights share its timing.
    func flyingHair(_ p: Pose, _ f: FlightPose) {
        let phase = f.beat.age * tau

        func curl(_ x: Double, _ y: Double) -> CGPoint {
            let u = ease(164, 873, x)
            let bend = sin(phase - 0.0067 * x + 0.0052 * y)
            let high = u * (0.317 * (x - 167) * f.pitch + 24 * bend + 12 * p.curl + 13)
            return pt(x + u * (38 * p.sway + 16 * bend), y + high - u * (x - 200) * f.pitch)
        }
        let start = curl(136, 218)
        let mane = {
            self.quadTo(curl(179, 176), curl(245, 224))
            self.cubicTo(curl(373, 347), curl(418, 128), curl(687, 231))
            self.quadTo(curl(789, 263), curl(813, 199))
            self.cubicTo(curl(849, 271), curl(708, 244), curl(683, 312))
            self.quadTo(curl(773, 331), curl(712, 368))
            self.cubicTo(curl(631, 263), curl(397, 461), curl(283, 340))
            self.quadTo(curl(172, 332), curl(136, 286))
        }
        inked(.periwinkle, .plum, 1.48, start, mane)
        stencil(start, mane) {
            shape(.shadow, curl(197, 235)) {
                cubicTo(curl(442, 426), curl(493, 90), curl(783, 280))
                cubicTo(curl(748, 299), curl(441, 272), curl(498, 362))
                lineTo(curl(293, 387))
                lineTo(curl(204, 292))
            }
            shape(.silk, curl(236, 223)) {
                cubicTo(curl(392, 374), curl(620, 99), curl(790, 248))
                quadTo(curl(614, 147), curl(404, 291))
                quadTo(curl(241, 346), curl(236, 223))
            }
            shape(.dusky, curl(191, 263)) {
                cubicTo(curl(305, 355), curl(422, 277), curl(641, 288))
                quadTo(curl(424, 333), curl(758, 307))
                lineTo(curl(714, 401))
                lineTo(curl(229, 402))
            }
        }
        lock(
            curl(177, 231), curl(244, 422), curl(415, 271), curl(508, 305),
            curl(604, 343), curl(707, 360), curl(649, 377), 48, .periwinkle, .silk, .shadow)
        lock(
            curl(173, 225), curl(251, 342), curl(320, 283), curl(462, 221),
            curl(535, 189), curl(663, 132), curl(722, 209), 34, .silk, .ice, .shadow)
        lock(
            curl(351, 273), curl(466, 292), curl(517, 152), curl(646, 222),
            curl(733, 269), curl(901, 331), curl(890, 177), 29, .silk, .ice, .periwinkle)
        lock(
            curl(174, 288), curl(245, 380), curl(488, 216), curl(602, 226),
            curl(683, 233), curl(764, 324), curl(683, 342), 56, .silk, .ice, .shadow)
        lock(
            curl(129, 208), curl(282, 263), curl(256, 315), curl(344, 287),
            curl(435, 256), curl(459, 162), curl(577, 182), 32, .silk, .ice, .periwinkle)
        lock(
            curl(261, 299), curl(438, 341), curl(485, 191), curl(543, 191),
            curl(663, 191), curl(708, 223), curl(735, 186), 11, .ice, .glint, .periwinkle)
        lock(
            curl(201, 309), curl(349, 427), curl(561, 423), curl(703, 403),
            curl(799, 383), curl(820, 318), curl(864, 339), 12, .periwinkle, .silk, .shadow)
    }

    func airborneTrain(_ p: Pose, _ f: FlightPose) {
        let phase = f.beat.age * tau
        let hip = pt(469, 425)

        func flow(_ x: Double, _ y: Double) -> CGPoint {
            let u = ease(398, 1190, x)
            let wave = phase - 0.0048 * (x - 379) + 0.0027 * y
            let z = 22 * p.sway + 31 * sin(wave)
            return pt(x + u * z + 12 * u * p.curl, y + u * (26 * cos(wave) + 12 * p.curl) - 46 * u * p.reach)
        }
        let end = flow(1234, 242) + pt(17, 53 * sin(phase - 3.07))
        let join = flow(827, 358)
        let tangent = pt(156, 31 * sin(phase - 1.47))
        scaledTail(52, taper: 0.17) { t in
            if t < 0.49 {
                return cubic(hip, flow(592, 332), join - tangent, join, t / 0.49)
            } else if t < 0.86 {
                return cubic(join, join + tangent, end - pt(231, 84), end - pt(107, 84), (t - 0.49) / 0.37)
            }
            return cubic(end - pt(107, 84), end - pt(38, 84), end + pt(28, -43), end, (t - 0.86) / 0.14)
        }
        let under = {
            self.cubicTo(flow(513, 349), flow(686, 481), flow(931, 421))
            self.quadTo(flow(1063, 447), flow(990, 525))
            self.cubicTo(flow(879, 606), flow(849, 526), flow(752, 587))
            self.cubicTo(flow(667, 641), flow(624, 529), flow(576, 594))
            self.quadTo(flow(493, 646), flow(342, 471))
        }
        inked(.periwinkle, .lead, 1.68, 381, 414, under)
        stencil(381, 414, under) {
            shape(.shadow, flow(447, 432)) {
                quadTo(flow(624, 477), flow(910, 468))
                lineTo(flow(837, 578))
                quadTo(flow(729, 491), flow(683, 613))
                quadTo(flow(553, 499), flow(567, 622))
                lineTo(flow(405, 580))
            }
            shape(.silk, flow(420, 536)) {
                cubicTo(flow(591, 673), flow(644, 471), flow(783, 584))
                quadTo(flow(694, 553), flow(756, 618))
                lineTo(flow(483, 674))
            }
        }

        let far = f.farAnkle
        let k = f.farKnee
        let leg = {
            self.quadTo(hip + pt(87, 32), k + pt(3, -33))
            self.cubicTo(k + pt(83, -30), far + pt(-100, -11), far + pt(1, -14))
            self.quadTo(far + pt(32, 0), far + pt(13, 18))
            self.cubicTo(far + pt(-153, -1), k + pt(63, 31), k + pt(-7, 31))
            self.cubicTo(k + pt(-37, 31), hip + pt(71, 123), hip + pt(-21, 52))
        }
        inked(.skin, .plum, 1.66, hip, leg)
        stencil(hip, leg) {
            shape(.flush, k + pt(-47, -60)) {
                quadTo(k + pt(84, 27), far + pt(-3, -9))
                lineTo(far + pt(-5, -61))
            }
            shape(.rose, hip) {
                lineTo(k + pt(37, -59))
                cubicTo(k + pt(-7, -16), k + pt(46, -11), k + pt(73, 9))
                quadTo(k + pt(31, -14), k + pt(-28, 5))
                quadTo(k + pt(-78, 19), hip + pt(-25, 94))
            }
            shape(.ice, k) {
                quadTo(k + pt(79, 3), far + pt(-15, 7))
                quadTo(k + pt(61, 19), k)
            }
        }
        place(far, 0.127 + 0.36 * f.beat.lift(0.387)) { streamShoe() }
        let landing = f.ankle
        let knee = f.knee
        let axis = dir(atan2(landing.y - knee.y, landing.x - knee.x))
        let up = pt(axis.y, -axis.x)
        let calf = knee.to(landing, 0.43)
        let tuck = knee + axis * 33 + up * 14
        let thigh = hip - knee
        let near = {
            self.cubicTo(hip + pt(49, 39), tuck + thigh * 0.394, tuck + thigh * 0.05)
            self.quadTo(tuck, tuck + axis * 11.3)
            self.quadTo(calf + up * 35, landing + up * 13)
            self.lineTo(landing - up * 15)
            self.cubicTo(calf - up * 9, knee + pt(67, 27), knee + pt(7, 28))
            self.cubicTo(knee + pt(-17, 32), knee + pt(-36, 13), knee + pt(-31, -8))
            self.quadTo(knee + pt(-34, -47), hip + pt(-49, -8))
        }
        inked(.skin, .plum, 1.62, hip + pt(41, -6), near)
        stencil(hip.x + 41, hip.y - 6, near) {
            shape(.flush, knee + pt(-49, -74)) {
                cubicTo(knee + pt(-19, -161), hip + pt(21, 15), hip + pt(88, 30))
                lineTo(hip + pt(20, -54))
                lineTo(hip + pt(-58, -19))
            }
            shape(.flush, knee + pt(-7, -4)) {
                quadTo(knee + pt(23, -31), tuck + thigh * 0.066)
                quadTo(tuck - axis * 9, knee + pt(-7, -4))
            }
            shape(.flush, calf + up * 7) {
                quadTo(calf + axis * 12 + up * 2, landing + up * 6)
                lineTo(landing + up * 25)
                quadTo(calf + up * 31, calf + up * 7)
            }
            shape(.ice, knee + pt(-21, -5)) {
                quadTo(knee + pt(-16, 32), calf - up * 11)
                quadTo(knee + pt(12, 31), knee + pt(-21, -5))
            }
            path(.rose, 0.94, knee + pt(-14, 5)) { quadTo(knee + pt(-10, 11), knee + pt(-2, 11)) }
            let band = hip.to(knee, 0.431)
            let r = atan2(knee.y - hip.y, knee.x - hip.x) - .pi / 2
            place(band, r) {
                path(.lead, 1.3, -7, -88) { quadTo(1, -42, -6, -11) }
                for j in 0..<6 {
                    let d = Double(j)
                    crystal(-6 + sin(0.7 * d) * 2.8, -13 - 12 * d, 3.2, 6.1, .ice)
                }
                path(.plum, 1.8, -63, 1) { quadTo(0, -23, 67, 2) }
                path(.glint, 0.97, -63, 0) { quadTo(0, -24, 67, 1) }
                for index in -6...6 {
                    let i = Double(index)
                    crystal(i * 9.9, -11 + 0.3 * i * i, 4.27, 4.91, .silk)
                }
                path(.plum, 0.91, -38, -6) { quadTo(-26, 21, -11, -11) }
                crystal(-26, 11, 5.7, 11, .ice)
            }
        }
        place(landing, atan2(axis.y, axis.x) + 0.213) { streamShoe() }
        let upper = {
            self.cubicTo(flow(493, 389), flow(596, 463), flow(755, 360))
            self.cubicTo(flow(794, 344), flow(838, 355), flow(878, 381))
            self.cubicTo(flow(1058, 443), flow(1103, 214), flow(1227, 277))
            self.quadTo(flow(1172, 292), flow(1204, 346))
            self.cubicTo(flow(1284, 413), flow(1191, 444), flow(1138, 395))
            self.cubicTo(flow(1089, 425), flow(1101, 488), flow(1046, 496))
            self.cubicTo(flow(1134, 522), flow(1127, 451), flow(1193, 519))
            self.quadTo(flow(1154, 504), flow(1143, 553))
            self.cubicTo(flow(1069, 610), flow(1011, 499), flow(960, 542))
            self.cubicTo(flow(878, 584), flow(878, 447), flow(764, 471))
            self.cubicTo(flow(681, 447), flow(608, 563), flow(506, 478))
            self.quadTo(flow(436, 427), flow(416, 428))
            self.cubicTo(flow(405, 453), flow(406, 495), flow(409, 506))
            self.quadTo(flow(391, 483), flow(315, 457))
        }
        inked(.silk, .plum, 1.55, 365, 424, upper)
        stencil(365, 424, upper) {
            shape(.shadow, flow(407, 423)) {
                cubicTo(flow(541, 516), flow(697, 438), flow(749, 398))
                quadTo(flow(774, 445), flow(887, 381))
                cubicTo(flow(831, 479), flow(685, 454), flow(684, 513))
                lineTo(flow(468, 531))
            }
            shape(.periwinkle, flow(743, 394)) {
                cubicTo(flow(802, 379), flow(954, 509), flow(1173, 328))
                quadTo(flow(925, 524), flow(865, 459))
                quadTo(flow(741, 470), flow(743, 394))
            }
            shape(.silk, flow(622, 502)) {
                cubicTo(flow(876, 307), flow(828, 567), flow(1046, 492))
                quadTo(flow(1061, 568), flow(1156, 550))
                lineTo(flow(1087, 617))
                lineTo(flow(774, 486))
            }
            shape(.ice, flow(501, 466)) {
                cubicTo(flow(629, 535), flow(702, 369), flow(822, 377))
                quadTo(flow(704, 423), flow(718, 458))
                quadTo(flow(572, 513), flow(501, 466))
            }
            shape(.ice, flow(782, 416)) {
                quadTo(flow(968, 526), flow(1155, 320))
                quadTo(flow(972, 566), flow(782, 416))
            }
            shape(.shadow, flow(1186, 251)) {
                cubicTo(flow(1113, 367), flow(1242, 438), flow(1136, 395))
                quadTo(flow(1125, 443), flow(1221, 470))
                lineTo(flow(1291, 268))
            }
            shape(.periwinkle, flow(811, 440)) {
                cubicTo(flow(970, 487), flow(1054, 402), flow(1103, 481))
                quadTo(flow(1079, 450), flow(1001, 530))
                lineTo(flow(821, 447))
            }
            shape(.ice, flow(378, 435)) {
                quadTo(flow(422, 421), flow(406, 462))
                lineTo(flow(386, 451))
            }
            shape(.ice, flow(854, 447)) {
                cubicTo(flow(1031, 479), flow(1008, 551), flow(1178, 513))
                quadTo(flow(1073, 584), flow(958, 506))
                quadTo(flow(904, 476), flow(854, 447))
            }
            shape(.shadow, flow(1001, 551)) {
                quadTo(flow(1037, 487), flow(1135, 565))
                lineTo(flow(998, 587))
            }
            shape(.periwinkle, flow(731, 459)) {
                cubicTo(flow(843, 375), flow(911, 538), flow(997, 514))
                quadTo(flow(928, 523), flow(897, 496))
                quadTo(flow(863, 457), flow(835, 493))
            }
            shape(.ice, flow(954, 404)) {
                cubicTo(flow(968, 465), flow(1103, 353), flow(1177, 331))
                quadTo(flow(1046, 447), flow(954, 404))
            }
            path(.lead, 1.4, flow(420, 427)) { cubicTo(flow(636, 547), flow(750, 263), flow(837, 376)) }
            path(.dusky, 1.53, flow(759, 411)) { cubicTo(flow(977, 470), flow(1036, 390), flow(1140, 395)) }
            path(.shadow, 1.54, flow(844, 424)) { quadTo(flow(1003, 428), flow(1046, 496)) }
            for (x, y, r) in [(924.0, 462.0, 17.0), (1053, 458, 19), (1136, 343, 18)] {
                let rose = flow(x, y)
                clasp(rose.x, rose.y, r, 0.044 * p.curl)
            }
        }

        // A return on the slit rolls over the upper skirt. Its two edges
        // share the same wind as the lining and the embroidered hem.
        inked(.silk, .plum, 1.42, 420, 418) {
            cubicTo(flow(607, 517), flow(667, 349), flow(772, 339))
            quadTo(flow(831, 331), flow(846, 377))
            quadTo(flow(816, 359), flow(798, 389))
            quadTo(flow(762, 384), flow(758, 418))
            cubicTo(flow(705, 399), flow(624, 528), flow(483, 456))
            quadTo(flow(449, 439), flow(420, 418))
        }
        shape(.periwinkle, flow(543, 453)) {
            cubicTo(flow(637, 493), flow(741, 344), flow(808, 354))
            quadTo(flow(782, 357), flow(765, 390))
            cubicTo(flow(722, 378), flow(647, 490), flow(543, 453))
        }
        shape(.ice, flow(661, 402)) {
            quadTo(flow(770, 320), flow(812, 353))
            quadTo(flow(767, 343), flow(661, 402))
        }
        path(.dusky, 1.2, flow(758, 418)) { quadTo(flow(761, 347), flow(818, 352)) }
        clasp(445, 422, 19.2, 0.17)
    }
}
