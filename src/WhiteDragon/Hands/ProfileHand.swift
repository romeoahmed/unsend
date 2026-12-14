import CoreGraphics

enum Gesture {
    case rest
    case post(Double)
    case point
    case pane(Double)
    case cradle(Palm)
    case reach(Double)

    // All views of the pointing hand use the same three bone lengths.
    var indexFinger: Finger {
        let angles: (Double, Double, Double) =
            switch self {
            case .pane(let withdrawal):
                (0.161 - 0.216 * withdrawal, 0.293 + 0.426 * withdrawal, 0.196 + 0.792 * withdrawal)
            case .reach(let fall):
                (-0.083 + 0.157 * fall, 0.022 + 0.56 * fall, 0.085 + 0.84 * fall)
            case .point:
                (0.119, 0.077, -0.057)
            default:
                (-0.039, 0.085, 0.21)
            }
        return Finger(pt(-58, -14), (17.68, 9.78, 10.71), angles.0, angles.1, angles.2)
    }
}

extension Canvas {
    func profileHand(_ p: Pose, at wrist: CGPoint) {
        func edge(_ curl: Double, _ lift: Double) {
            place(wrist, p.wristAngle - .pi / 2) {
                edgeHand(p.gesture.indexFinger, curl, lift)
            }
        }
        switch p.gesture {
        case .cradle(let hand):
            place(wrist, p.palmAngle) { openPalm(hand) }
            place(wrist, p.lowerAngle - .pi / 2, 0.91) { wristCuff() }
        case .rest:
            place(wrist, p.wristAngle) { relaxedHand(p, curl: 0.28 + 0.13 * p.sway) }
        case .post(let release):
            place(wrist, p.wristAngle - .pi / 2) { holdingLetter(release) }
        case .pane(let f): edge(0.224 + 0.361 * f, 1 - 0.23 * f)
        case .point: edge(0.795, 0.43)
        case .reach(let fall): edge(-0.157 + 0.375 * fall, 0.92 - 0.22 * fall)
        }
    }

    private func edgeHand(_ index: Finger, _ a: Double, _ lift: Double) {
        let ringCurl = ease(-0.235, 1.1, a)
        let c = ease(-0.295, 1, a)
        let middle = Finger(
            pt(-56.2, -5.04), (16.9, 10.8, 10.1),
            0.143 + 0.563 * a, 0.388 + 1.461 * a, 0.55 + 1.781 * a)
        let ring = Finger(
            pt(-53.4, 3.17), (14.8, 9.23, 8.92),
            0.18 + 0.603 * ringCurl, 0.558 + 1.39 * ringCurl, 0.74 + 1.81 * ringCurl)
        let little = Finger(
            pt(-47, 10.2), (11.7, 7.27, 6.8),
            0.22 + 0.59 * c, 0.63 + 1.48 * c, 1.12 + 1.54 * c)
        context.setLineJoin(.round)
        drawFinger(index, 4.53)
        drawFinger(middle, 4.26)
        drawFinger(ring, 3.92)
        drawFinger(little, 3.51)

        // The wrist, thenar eminence, thumb and first web have one contour.
        // The short value change in the web ends well before the wrist.
        let h = 9.1 * (1 - lift)
        let top = {
            self.cubicTo(-7, -11, -11, -10.6, -17, -13.84)
            self.cubicTo(-22, -17, -28, -25 + h * 0.55, -34, -28 + h * 0.67)
            self.quadTo(-37, -29.3 + h * 0.72, -45, -33.15 + h * 0.95)
            self.quadTo(-49, -35.1 + h, -54, -33.4 + h)
            self.quadTo(-62.4, -32.9 + h, -63.6, -30.32 + h)
            self.cubicTo(-65.2, -26.3 + h, -58.3, -24.61 + h, -51, -26.14 + h)
            self.quadTo(-44, -22.7 + h * 0.53, -43.6, -21.45 + h * 0.38)
            self.quadTo(-46.5, -19.28, -51, -19.46)
            self.quadTo(-56, -19.52, -60.31, -18.9)
        }

        let heel = little.root + pt(0, 3.51 * 1.15).rotated(-little.proximalAngle)
        let lower = {
            self.quadTo(heel + pt(3.8, 0).rotated(-little.proximalAngle), pt(-36, 13.32))
            self.cubicTo(-27, 13.8, -17, 9.2, 4, 11.6)
        }
        shape(.skin, 4, -12) {
            top()
            quadTo(-61, -13.4, -59.1, -10)
            quadTo(-58.71, -8.4, -60.02, -6.3)
            quadTo(-60.6, -4, -57.13, -1.57)
            quadTo(-55.52, -0.66, -56.43, 2.82)
            quadTo(-57.23, 6.61, -52.12, 6.5)
            quadTo(pt(-49.4, 6.83), heel)
            lower()
        }
        shape(.flush, -43.6, -21.31 + h * 0.38) {
            quadTo(-44, -22.4 + h * 0.54, -51, -26.2 + h)
            cubicTo(-59, -24.8 + h, -63, -26.8 + h, -63.2, -28.8 + h)
            quadTo(-56, -26.8 + h, -51, -28.2 + h)
            quadTo(-43.5, -23.9 + h * 0.67, -39.8, -24 + h * 0.45)
            quadTo(-35, -24 + h * 0.51, -33, -23.19 + h * 0.5)
        }
        inked(.silk, .lead, 0.42, -63.51, -30.1 + h) {
            quadTo(-62, -32.21 + h, -56, -32.38 + h)
            lineTo(-56.5, -29 + h)
            quadTo(-60, -27.3 + h, -63.66, -30.1 + h)
        }
        path(.plum, 0.86, 4, -12, top)
        shape(.flush, heel) {
            lower()
            lineTo(2, 9)
            quadTo(-18, 7, -26, 10)
            quadTo(-35, 13, -39, 11.4)
        }
        path(.plum, 0.86, heel, lower)
        for (x, y, length) in [(-54.0, -9.0, 12.3), (-49, -0.75, 16.1), (-43, 6.1, 9.9)] {
            shape(.rose.alpha(0.67), x, y) {
                quadTo(x + 4, y + 1.9, x + length, y + 0.53)
                quadTo(x + 4, y + 0.78, x, y)
            }
        }
        wristCuff()
    }

    // The far fingers hold the letter from behind. Its edge goes between
    // this pass and the thumb, never through the silhouette of the wrist.
    private func holdingLetter(_ release: Double) {
        let s = ease(0.08, 0.94, release)
        let r = ease(0.21, 1, release)
        drawFinger(
            Finger(pt(-43, 6.9), (14.8, 8.12, 7.91), 0.06 + 0.22 * r, 0.52 + 0.12 * r, 0.72 + 0.21 * r),
            3.74, .flush, nail: 0)
        drawFinger(
            Finger(pt(-48, 1.26), (15.9, 10.3, 9.3), -0.151 + 0.33 * r, 0.29 + 0.39 * r, 0.71 + 0.47 * r),
            3.91, .flush, nail: 0)
        drawFinger(
            Finger(pt(-51, -5.17), (17.8, 12.19, 11), -0.11 + 0.28 * s, 0.246 + 0.31 * s, 0.482 + 0.27 * s),
            4.24, .skin, nail: 0.47 * s)
        let index = Finger(
            pt(-52, -15.51 + 1.22 * s), (19, 12.9, 12.1),
            -0.172 + 0.018 * s, 0.37 - 0.223 * s, 0.541 - 0.231 * s)
        drawFinger(index, 4.12, .skin, nail: 0.59 * s)
        let slip = ease(0.17, 0.49, release)
        let top = {
            self.quadTo(-18, -10, -29, -15 + 4.1 * slip)
            self.quadTo(-44, -21 + 6.6 * slip, -58, -21.31 + 1.62 * s)
        }
        let heel = {
            self.quadTo(-23, 15.2, -12, 12)
            self.lineTo(4, 11)
        }
        shape(.skin, 4, -11) {
            top()
            quadTo(-55.5, -13.5, -57.6, -9.4)
            cubicTo(-59.8, -7.3, -56.6, 7.1, -48.1, 10.34)
            heel()
        }
        path(.plum, 0.86, 4, -11, top)
        shape(.flush, -64, -12) {
            quadTo(-53.2, -9.2, -54.1, -12.7)
            quadTo(-50.1, -11.1, -47.9, -5.9)
            quadTo(-52.5, -10.2, -64, -12)
        }
        shape(.flush, -48.1, 10.34) {
            heel()
            lineTo(4, 8.1)
            quadTo(-9, 7, -13, 8)
            quadTo(-27.6, 12.1, -48.1, 10.34)
        }
        path(.plum, 0.91, -48.1, 10.34, heel)
        wristCuff()
    }

    func sealingThumb(_ release: Double) {
        let lift = ease(0, 0.85, release)
        let hinge = pt(-32, -10)

        func d(_ x: Double, _ y: Double) -> CGPoint {
            hinge + (pt(x, y) - hinge).rotated(0.563 * lift)
        }
        let base = pt(-4.3, -10.79)
        let upper = {
            self.cubicTo(pt(-28, -11), d(-36, -10.95), d(-45, -12.1))
        }
        let bridge = {
            self.quadTo(d(-53, -14.6), d(-60, -15))
        }
        let tip = {
            self.cubicTo(d(-67, -15.6), d(-72, -16), d(-72, -11.4))
            self.quadTo(d(-71, -7.4), d(-64, -5.83))
        }
        shape(.skin, base) {
            upper()
            bridge()
            tip()
            quadTo(d(-49, -4.2), d(-43, -0.1))
            cubicTo(d(-39, 3.3), pt(-26, 11), pt(-13, 8.1))
            quadTo(-18, 2, -6, -6)
        }
        shape(.flush, d(-71, -10)) {
            quadTo(d(-66, -6), d(-56, -6))
            cubicTo(d(-40, -6), pt(-35, 7), pt(-20, 8.5))
            quadTo(pt(-33, 10), d(-44, 0))
            quadTo(d(-52, -4), d(-59, -4.6))
            quadTo(d(-66, -5), d(-71, -10))
        }
        path(.plum, 0.78, d(-60, -15), tip)
        let rim = ease(0.47, 0.75, lift)
        path(.plum.alpha(rim), 0.76, base, upper)
        path(.plum, 0.72, d(-45, -12.1), bridge)
        shape(.rose, d(-64.4, -6.2)) {
            quadTo(d(-57, -4), d(-53, -3.94))
            quadTo(d(-61, -4.59), d(-64.4, -5.48))
        }
        inked(.silk, .lead, 0.46, d(-71.8, -11.3)) {
            quadTo(d(-71, -16), d(-63, -14.1))
            quadTo(d(-61, -12), d(-62.6, -9.1))
            quadTo(d(-71, -8), d(-71.8, -11.3))
        }
        path(.rose, 0.49, d(-55, -11.8)) { quadTo(d(-55, -8), d(-55.6, -7.3)) }
    }
}
