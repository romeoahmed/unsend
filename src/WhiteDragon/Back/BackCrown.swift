import CoreGraphics

extension Canvas {
    // The crown turns with the horns. Wind only reaches the loose lengths
    // below the ears, with another delay where the hair curls at the waist.
    func backCrown(_ p: Pose) {
        let yaw = 17 * p.turn
        let nod = 7 * p.nod
        let cross = 13 * p.curl + 19 * p.air
        let toss = 39 * p.sway + 33 * p.air + 69 * p.drift + 44 * p.unfolding
        let sweep = 41 * sin(2.75 * p.time - 1.32) * p.air + 65 * p.air + 74 * p.drift + 69 * p.unfolding

        func at(_ x: Double, _ y: Double) -> CGPoint {
            let a = ease(162, 377, y)
            let b = ease(319, 508, y)
            let c = ease(501, 660, y)
            let breeze = mix(mix(mix(yaw, cross, a), toss, b), sweep, c)
            let curl = sin(3.19 * p.time + x * 0.036 - y * 0.009) * p.air

            return pt(
                x + breeze + (8 * b + 7 * c) * curl,
                y + nod * (1 - a) + 13 * b * curl - 8 * c * p.air)
        }
        place(yaw, 83 + nod, -0.108 + 0.14 * p.sway) {
            inked(.silk, .lead, 1.14, 0, 2) {
                cubicTo(17, -14, 3, -31, -20, -22)
                cubicTo(-2, -42, 30, -19, 5, 2)
            }
            path(.shadow, 1.24, -14, -25) { quadTo(16, -36, 6, -9) }
        }
        for s in [-1.0, 1] {
            scope {
                if s < 0 { mirror() }
                let x = yaw * s
                place(62.7 + x, 141 + nod, -0.225, 0.515) { horn() }
                inked(.skin, .plum, 1.27, 54 + x, 176 + nod) {
                    quadTo(78 + x, 181 + nod, 97 + x, 178 + nod)
                    quadTo(76 + x, 196 + nod, 55 + x, 202 + nod)
                }
                shape(.rose, 60 + x, 184 + nod) {
                    quadTo(68 + x, 184 + nod, 87 + x, 182 + nod)
                    lineTo(62 + x, 195 + nod)
                }
                path(.lead, 1.12, 72 + x, 186 + nod) { quadTo(70 + x, 194 + nod, 73 + x, 202 + nod) }
                crystal(73 + x, 205 + nod, 4.5, 8.6, .pearl)
            }
            lock(
                at(s * 55, 147), at(s * 72, 187), at(s * 79, 213), at(s * 78, 231),
                at(s * 80, 259), at(s * 74, 261), at(s * 107, 258),
                8, .silk, .ice, .shadow)
            lock(
                at(s * 53, 167), at(s * 67, 232), at(s * 112, 269), at(s * 114, 301),
                at(s * 117, 332), at(s * 86, 354), at(s * 88, 361),
                6.6, .pearl, .ice, .shadow)
        }
        let edge = {
            self.cubicTo(at(9, 78), at(28, 82), at(39, 93))
            self.cubicTo(at(69, 119), at(61, 174), at(94, 168))
            self.quadTo(at(76, 184), at(59, 157))
            self.cubicTo(at(52, 218), at(110, 261), at(76, 339))
            self.cubicTo(at(55, 386), at(106, 408), at(85, 460))
            self.quadTo(at(74, 495), at(96, 488))
            self.quadTo(at(91, 510), at(66, 503))
            self.cubicTo(at(81, 536), at(47, 554), at(66, 565))
            self.quadTo(at(35, 576), at(53, 595))
            self.quadTo(at(38, 604), at(22, 592))
            self.cubicTo(at(47, 627), at(0, 659), at(-16, 621))
            self.quadTo(at(-5, 627), at(3, 604))
            self.cubicTo(at(-28, 619), at(-34, 591), at(-51, 594))
            self.cubicTo(at(-78, 594), at(-51, 554), at(-74, 535))
            self.quadTo(at(-88, 524), at(-66, 500))
            self.quadTo(at(-89, 514), at(-97, 485))
            self.cubicTo(at(-74, 505), at(-115, 446), at(-76, 397))
            self.cubicTo(at(-38, 345), at(-102, 339), at(-77, 256))
            self.cubicTo(at(-57, 192), at(-76, 119), at(-36, 91))
            self.quadTo(at(-14, 77), at(0, 86))
        }
        let root = at(0, 86)
        inked(.silk, .plum, 1.72, root, edge)
        stencil(root, edge) {
            for s in [-1.0, 1] {
                shape(.periwinkle, at(s * 27, 92)) {
                    cubicTo(at(s * 94, 167), at(s * 31, 255), at(s * 77, 347))
                    cubicTo(at(s * 27, 279), at(s * 85, 181), at(s * 27, 92))
                }
                shape(.periwinkle, at(s * 41, 132)) {
                    cubicTo(at(s * 62, 221), at(s * 16, 229), at(-s * 6, 369))
                    cubicTo(at(-s * 6, 271), at(s * 45, 209), at(s * 41, 132))
                }
                shape(.ice, at(s * 12, 91)) {
                    cubicTo(at(s * 43, 107), at(s * 49, 170), at(s * 22, 223))
                    quadTo(at(s * 32, 153), at(s * 12, 91))
                }
                path(.periwinkle, 1.18, at(s * 6, 87)) {
                    cubicTo(at(s * 35, 75), at(s * 69, 148), at(s * 50, 191))
                }
                shape(.shadow, at(s * 61, 225)) {
                    cubicTo(at(s * 118, 349), at(s * 21, 357), at(s * 92, 477))
                    lineTo(at(s * 106, 609))
                    lineTo(at(0, 666))
                    quadTo(at(s * 28, 603), at(s * 11, 565))
                    cubicTo(at(s * 74, 466), at(s * 7, 351), at(s * 55, 291))
                    quadTo(at(s * 73, 257), at(s * 61, 225))
                }
            }
            shape(.shadow, at(0, 85)) {
                quadTo(at(-26, 82), at(-16, 179))
                quadTo(at(-24, 113), at(1, 92))
                quadTo(at(22, 106), at(18, 147))
                quadTo(at(20, 96), at(0, 85))
            }
            shape(.periwinkle, at(-3, 155)) {
                quadTo(at(1, 232), at(14, 246))
                lineTo(at(34, 188))
                quadTo(at(36, 211), at(12, 270))
                quadTo(at(-7, 204), at(-3, 155))
            }
            shape(.shadow, at(-42, 126)) {
                cubicTo(at(-71, 228), at(10, 302), at(-2, 346))
                cubicTo(at(9, 266), at(-60, 206), at(-42, 126))
            }
            shape(.periwinkle, at(-29, 208)) {
                quadTo(at(-19, 262), at(2, 283))
                lineTo(at(6, 270))
                quadTo(at(-17, 238), at(-29, 208))
            }
            shape(.ice, at(-52, 187)) {
                quadTo(at(-61, 253), at(-22, 312))
                quadTo(at(-45, 242), at(-52, 187))
            }
            shape(.shadow, at(25, 249)) {
                cubicTo(at(20, 294), at(-30, 319), at(8, 396))
                cubicTo(at(-17, 314), at(22, 311), at(25, 249))
            }
        }
        for s in [-1.0, 1] {
            let phase = s * 9
            let y = 394 + phase
            let tip = at(s * 97, 491 - phase)
            let side = at(s * 56, 289)

            shape(.silk, side) {
                cubicTo(at(s * 65, 368), at(s * 29, 374), at(s * 74, 423))
                quadTo(at(s * 101, 455), at(s * 69, 491))
                quadTo(at(s * 55, 505), tip)
                cubicTo(at(s * 49, 512), at(s * 16, y), at(s * 26, 343))
            }

            // A long ribbon turning back on itself, with a shorter inner curl.
            inked(.silk, .shadow, 1.19, at(s * 59, 241)) {
                cubicTo(at(s * 55, 321), at(s * 77, y - 68), at(s * 45, y - 28))
                cubicTo(at(s * 20, y + 24), at(s * 123, y + 56), tip)
                cubicTo(at(s * 65, y + 96), at(s * 105, y + 57), at(s * 40, y + 26))
                cubicTo(at(s * 11, y + 4), at(s * 11, y - 74), at(s * 59, 241))
            }
            shape(.ice, at(s * 49, 286)) {
                quadTo(at(s * 23, 352), at(s * 41, 395))
                quadTo(at(s * 31, 361), at(s * 49, 286))
            }
            shape(.periwinkle, at(s * 62, 288)) {
                cubicTo(at(s * 75, 361), at(s * 31, 363), at(s * 62, 417))
                quadTo(at(s * 25, 384), at(s * 41, 356))
                quadTo(at(s * 60, 327), at(s * 62, 288))
            }
            lock(
                at(s * 42, 327), at(s * 54, 358), at(s * 37, y), at(s * 59, y + 17),
                at(s * 94, y + 46), at(s * 50, 508), at(s * 89, 486),
                24, .silk, .ice, .periwinkle, .shadow)
            lock(
                at(s * 15, 312), at(s * 1, 420), at(s * 89, 403), at(s * 70, 463 + phase),
                at(s * 54, 505), at(s * 39, 534), at(s * 69, 541 + phase),
                33, .silk, .ice, .periwinkle, .shadow)
            lock(
                at(s * 57, 434), at(s * 62, 500), at(s * 12, 507), at(s * 38, 555 + phase),
                at(s * 57, 601), at(s * 76, 549), at(s * 70, 553),
                24, .pearl, .ice, .periwinkle, .shadow)
        }
        let turn = at(-2, 335)
        inked(.silk, .shadow, 1.2, turn) {
            cubicTo(at(3, 421), at(75, 463), at(35, 509))
            cubicTo(at(14, 531), at(5, 549), at(21, 571))
            cubicTo(at(59, 627), at(3, 653), at(-16, 621))
            cubicTo(at(38, 638), at(-46, 584), at(-22, 535))
            quadTo(at(-70, 556), at(-57, 512))
            cubicTo(at(-16, 475), at(-62, 431), turn)
        }
        shape(.periwinkle, at(-3, 378)) {
            cubicTo(at(-22, 455), at(78, 444), at(31, 508))
            quadTo(at(8, 538), at(12, 563))
            quadTo(at(1, 534), at(25, 501))
            cubicTo(at(55, 457), at(-40, 445), at(-3, 378))
        }
        shape(.ice, at(-11, 403)) {
            cubicTo(at(-50, 453), at(55, 474), at(-3, 539))
            cubicTo(at(20, 480), at(-54, 470), at(-11, 403))
        }
        shape(.periwinkle, at(-27, 460)) {
            cubicTo(at(30, 530), at(-33, 536), at(-9, 574))
            cubicTo(at(5, 591), at(29, 611), at(-6, 626))
            cubicTo(at(12, 609), at(-17, 588), at(-21, 577))
            cubicTo(at(-40, 538), at(11, 532), at(-27, 460))
        }
        lock(
            at(-21, 379), at(-79, 434), at(-30, 469), at(-26, 497),
            at(-22, 525), at(-46, 550), at(-73, 531), 26, .silk, .ice, .periwinkle, .shadow)
        lock(
            at(-3, 494), at(-35, 521), at(-73, 584), at(-27, 594),
            at(11, 601), at(-35, 542), at(29, 525), 19, .silk, .ice, .periwinkle, .shadow)

        // The clasp is on her anatomical left, screen left from the rear.
        place(-70 + yaw, 147 + nod) {
            place(0, 17, 0, 0.506) { templeDrop(0.7 * p.swing, p) }
            clasp(0, 0, 22.2, -0.17 - 0.031 * p.turn)
        }
    }
}
