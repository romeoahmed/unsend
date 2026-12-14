import CoreGraphics

// Two drawings on the same 1086 × 1448 registration. The first pair of
// coordinates belongs to the front view, the second to the left three-quarter
// view. Matching Bézier handles let the cheek overlap the far eye on the turn.
struct Portrait {
    let travel: Double
    let slide: CGPoint
    let roll: Double
    let pivot = pt(553, 758)

    init(_ p: Pose) {
        let turn = sat(-(p.yaw + 0.063 * p.turn) / 0.64)

        // Ease through front-on without slowing the central sweep.
        let t = turn * ease(0, 0.13, turn) + (1 - turn) * ease(0.87, 1, turn)
        travel = t

        // Remove the cant of the second drawing before applying the acting
        // cue. The same hinge carries the shadow cast onto the throat.
        slide = pt(31 * p.turn * (1 - 0.57 * t), 19 * p.nod)
        roll = p.tilt + 0.134 * t
    }

    func callAsFunction(_ x: Double, _ y: Double, _ u: Double, _ v: Double) -> CGPoint {
        pt(mix(x, u, travel), mix(y, v, travel))
    }

    func eye(_ side: Double) -> CGPoint {
        side < 0 ? self(465, 583, 367, 595) : self(627, 577, 490, 555)
    }

    func width(_ side: Double) -> Double { mix(1, side < 0 ? 0.69 : 1.05, travel) }

    func mouth(_ p: Pose) -> CGPoint {
        self(552, 697, 439, 686) + pt(12 * p.turn - 7 * sin(.pi * travel), 9 * p.nod)
    }

    func projectedMouth(_ p: Pose) -> CGPoint {
        let point = (mouth(p) - pivot).rotated(roll) + pivot + slide
        return pt(0, 330 + p.breath) + (point - pt(553, 580)) * (1 / 1.68)
    }

    var chin: CGPoint { self(554, 765, 457, 755) + pt(-4, 4) * sin(.pi * travel) }
}

extension Pose {
    func cheekLift(_ side: Double) -> Double {
        let start = side < 0 ? 0.04 : 0.18
        return 0.37 * smile + 0.63 * ease(start, start + 0.82, smile)
    }
}

extension Canvas {
    func drawPortrait(_ p: Pose, portrait: Bool = true) {
        let k = Portrait(p)
        let breath = portrait ? p.breath : 0
        camera(pt(553, 580), pt(0, 330 + breath), 1 / 1.68) {
            context.setLineJoin(.round)
            context.setLineCap(.round)
            if portrait { longHair(p, k) }
            camera(k.pivot, k.pivot + k.slide, 1, k.roll) { cranium(k) }
            if portrait { yoke(p, k) }
            camera(k.pivot, k.pivot + k.slide, 1, k.roll) {
                cheeks(p, k)
                fringeAndHorns(p, k)
                fallingLocks(p, k, portrait: portrait, roll: k.roll)
                let knot = k(777, 456, 652, 445)
                place(knot, -k.roll) {
                    place(8, 59, 0, 1.9) { templeDrop(0.66 * p.swing - 0.11 * k.roll, p) }
                    clasp(0, 0, 66 + 3 * k.travel, 0.013 + k.roll)
                }
            }
        }
    }

    func jaw(_ p: Pose, _ k: Portrait) {
        let under = k.chin + pt(0, 5.4 * p.lip)
        cubicTo(k(393, 601, 337, 624), k(428, 677, 356, 675), k(458, 707, 390, 699))
        cubicTo(k(474, 725, 405, 712), k(535, 760, 445, 749), under + pt(-5, -1))
        quadTo(under, under + pt(4, -0.8))
        cubicTo(k(584, 756, 480, 749), k(638, 719, 550, 711), k(656, 694, 580, 666))
    }

    private func cheeks(_ p: Pose, _ k: Portrait) {
        let face = {
            self.jaw(p, k)
            self.cubicTo(k(693, 646, 611, 622), k(719, 588, 635, 588), k(715, 503, 616, 460))
            self.cubicTo(k(720, 296, 590, 281), k(418, 305, 326, 318), k(387, 518, 321, 538))
        }
        let base = k(387, 518, 321, 538)
        inked(.skin, .plum, 2.3, base, face)
        stencil(base, face) {
            if p.glow > 0 {
                gradient(
                    .rose.alpha(0.24 * p.glow), .rose.alpha(0), k(390, 580, 329, 587), k(535, 615, 471, 621))
            }
            shape(.rose.alpha(0.62), k(394, 658, 323, 661)) {
                quadTo(k(389, 617, 342, 598), k(405, 553, 334, 511))
                lineTo(k(422, 534, 335, 522))
                quadTo(k(417, 559, 333, 555), k(438, 580, 341, 576))
                lineTo(k(439, 519, 346, 542))
                quadTo(k(470, 495, 392, 505), k(494, 563, 391, 568))
                quadTo(k(553, 626, 410, 604), k(595, 619, 455, 602))
                quadTo(k(555, 598, 437, 590), k(555, 556, 430, 566))
                lineTo(k(569, 586, 444, 555))
                quadTo(k(608, 546, 449, 500), k(606, 482, 465, 481))
                quadTo(k(649, 584, 494, 552), k(692, 554, 568, 528))
                lineTo(k(740, 627, 646, 601))
                lineTo(k(825, 272, 613, 230))
                lineTo(k(275, 269, 217, 275))
                lineTo(k(324, 671, 272, 600))
            }
            shape(.rose.alpha(0.49), k(685, 515, 585, 516)) {
                quadTo(k(709, 632, 589, 574), k(641, 672, 508, 646))
                quadTo(k(682, 666, 567, 636), k(710, 618, 608, 600))
                lineTo(k(737, 545, 643, 547))
            }
            let shift = pt(12 * p.turn, 9 * p.nod)
            eyes(p, k)
            let tip = k(551, 641, 390, 632) + shift * 1.34 + pt(-9 * sin(k.travel * .pi), 0)
            place(tip) {
                shape(.rose.alpha(0.56), k(-0.75, -8, 7, -9)) {
                    quadTo(k(2.8, -4, 6, -4), k(3.8, -1, 0, -1))
                    lineTo(k(0, 6, 6, 10))
                    lineTo(k(-3.2, -1, -2, -1))
                }
                shape(.lead.alpha(0.82), k(-1.2, 3.5, -2, -1.5)) {
                    lineTo(k(1, 4.8, 1.5, 1))
                    lineTo(k(0.5, 9, 7.8, 12.2))
                }
            }

            let lip = k.mouth(p)
            place(lip, 0.026 * p.turn + 0.053 * k.travel) {
                context.scaleBy(x: 1 - 0.124 * k.travel, y: 1)
                portraitMouth(p)
            }
        }
    }

    private func portraitMouth(_ p: Pose) {
        let left = -9.6 * p.cheekLift(-1)
        let right = -9.6 * p.cheekLift(1)
        let gap = 17 * p.lip
        let w = 12 + 19 * p.smile + 1.7 * p.worry + 1.6 * p.tension + 11.6 * p.spread - 4.7 * p.roundness
        let bend = -2.3 + 7.1 * p.smile - p.tension - 2.6 * p.worry
        let lip = Ink.plum.to(.wine, 0.19 + 0.13 * p.smile)
        let open = ease(0, 3, gap)
        path(lip.alpha(1 - open), 2.31, -w, left) {
            cubicTo(-0.51 * w, bend, 0.39 * w, bend, w, right)
        }
        guard open > 0 else { return }
        let contour = {
            self.cubicTo(-0.51 * w, bend - 2 - 0.44 * gap, 0.39 * w, bend - 2.1 - 0.39 * gap, w, right)
            self.cubicTo(0.33 * w, bend + 2.6 + gap, -0.54 * w, bend + 2.4 + gap, -w, left)
        }
        shape(lip.alpha(open), -w, left, contour)
        stencil(-w, left, contour) {
            oval(1.2, bend + gap * 0.61 + 3, 0.76 * w, 4.1 + gap * 0.54, .rose.alpha(open))
            oval(1.1, bend + gap * 0.64 + 3, 0.42 * w, 3.7 + gap * 0.35, .flush.alpha(open))
            path(.ice.alpha(p.spread * ease(1.7, 4, gap)), 3.3, -0.58 * w, bend - 0.21 * gap) {
                quadTo(0, bend - 0.34 * gap, 0.57 * w, bend - 0.2 * gap)
            }
        }
        path(.ice.alpha(open), 1.9, -5.2, 6 + gap * 0.61) { quadTo(1, 7.33 + gap * 0.64, 6, 6 + gap * 0.61) }
    }

    // The tips of the eyelashes sit over the pale side locks like strokes
    // of ink on tracing paper. Only the tips are visible through the hair.
    func eyes(_ p: Pose, _ k: Portrait, tips: Bool = false) {
        for side in [-1.0, 1.0] {
            let at = k.eye(side) + pt(9 * p.turn, 9 * p.nod - 2 * side * p.turn)
            let tilt = mix(-0.037, side < 0 ? -0.312 : -0.256, k.travel)
            place(at, tilt) {
                context.scaleBy(x: side * k.width(side) - 0.031 * p.turn, y: 1)
                if tips {
                    context.clip(to: box(33, -40, 70, 62))
                }
                portraitEye(p, side, tips)
            }
        }
    }

    // Local x points towards the temple. All four handles of the upper and
    // lower lids meet at closure, also when the smile lifts one cheek first.
    private func portraitEye(_ p: Pose, _ side: Double, _ tips: Bool) {
        let a = sat(p.lid)
        let smile = p.cheekLift(side)
        let effort = sat(p.tension)
        let worry = p.worry
        let inner = mix(13 - 6 * smile, 3 + 4 * effort - 4 * worry, a)
        let outer = mix(12 - 12 * smile, -7 - 4 * effort + 5 * worry, a)
        let root = 23 - smile * 34
        let tip = 24 - smile * 39
        let top1 = mix(root, -12 - 4 * worry, a)
        let top2 = mix(tip, -15 - 4 * effort + 3 * worry, a)
        let bottom1 = mix(root, 28 - 10 * smile, a)
        let bottom2 = mix(tip, 27 - 13 * smile, a)
        let lash = Ink.plum.to(.lead, 0.14 + 0.21 * smile)

        if !tips {
            let brow = -65 - 5 * smile - worry * 8
            let pinch = 14 * worry - 9 * effort
            shape(.lead.alpha(0.66), -52, brow + 2 - pinch) {
                cubicTo(-21, brow - 10 + 0.44 * pinch, 46, brow - 4 + pinch, 79, brow + 15 + pinch)
                cubicTo(42, brow - 2 + pinch, -24, brow - 6 + 0.69 * pinch, -42, brow + 4 - pinch)
            }
            shape(.rose.alpha(0.47), -46, inner + 2) {
                cubicTo(-24, top1 - 29, 27, top2 - 28, 60, outer - 8)
                cubicTo(26, top2 - 17, -19, top1 - 23, -46, inner + 2)
            }
            path(.lead.alpha(0.75), 1.65, -37, inner - 15) {
                cubicTo(-13, top1 - 22, 17, top2 - 18, 51, outer - 19)
            }
            if a > 0.001 {
                let eyelids = {
                    self.cubicTo(-22, top1, 14, top2, 48, outer)
                    self.cubicTo(38, bottom2, -25, bottom1, -42, inner)
                }
                stencil(-42, inner, eyelids) {
                    rect(-51, -36, 110, 80, .ice)
                    let dx = p.gaze * side * 1.89 - 1
                    let dy = 4.1 + 1.9 * (1 - a) + 1.3 * p.nod + p.lookDown
                    place(dx, dy) {
                        if side < 0 { mirror() }
                        drawIris(.zero, 25.4, 27.4, p)
                    }
                    shape(.plum.alpha(0.34), -46, inner + 9) {
                        cubicTo(-22, top1 + 10, 21, top2 + 9, 55, outer + 9)
                        lineTo(72, -38)
                        lineTo(-48, -38)
                    }
                }

                let reveal = ease(0.15, 0.65, a)
                let line = Ink.lead.alpha(reveal)
                let lip = cubic(pt(-42, inner), pt(-25, bottom1), pt(38, bottom2), pt(48, outer), 0.46)
                shape(line, lip + pt(-21, 0.2)) {
                    quadTo(lip + pt(1, -2), lip + pt(35, -2))
                    quadTo(lip + pt(19, -4.6), lip + pt(-21, 0.2))
                }
                for t in [0.68, 0.79, 0.88] {
                    let root = cubic(pt(-42, inner), pt(-25, bottom1), pt(38, bottom2), pt(48, outer), t)
                    shape(line, root + pt(-3.4, -1.7)) {
                        lineTo(root + pt(2.7, -1))
                        lineTo(root + pt(6.4, 3))
                    }
                }
            }
        }

        // A broad, tapered stroke. Its two ends and the flicks keep their
        // weights as the lid descends. No stroke outlines the eyeball.
        shape(lash, -48, inner + 3) {
            cubicTo(-23, top1 - 12, 14, top2 - 14, 49, outer - 12)
            quadTo(67, outer - 6, 88, outer - 7)
            quadTo(69, outer - 2, 55, outer + 4)
            quadTo(44, outer + 15 * a, 32, outer + 22 * a)
            quadTo(43, outer + 10 * a, 47, outer)
            cubicTo(13, top2, -22, top1, -48, inner + 3)
        }
        shape(lash, 29, outer - 12) {
            quadTo(49, outer - 13, 60, outer - 22)
            quadTo(57, outer - 14, 50, outer - 8)
        }
        shape(lash, -13, top1 - 4) {
            quadTo(-14, top1 - 11, -20, top1 - 16)
            quadTo(-12, top1 - 13, -6, top1 - 7)
        }
        path(lash, 1.45, -29, inner - 8) { quadTo(-41, inner - 5, -48, inner) }
        path(.shadow.alpha(0.66), 1.5, 29, outer - 12) { quadTo(40, outer - 11, 53, outer - 8) }
    }
}
