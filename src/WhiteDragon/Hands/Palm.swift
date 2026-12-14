import CoreGraphics

// Left hand, seen across the thumb. The four fingers recede in the order
// index, middle, ring, little. Only the near side of the thumb shows a nail.
struct Palm {
    // Turn the pad about the middle joint before swinging the whole finger.
    // The control points at the web stay with the palm.
    struct Bend {
        let root, joint: CGPoint
        let swing, curl, projection: Double

        func callAsFunction(_ x: Double, _ y: Double) -> CGPoint {
            let p = pt(x, y)
            let angle = curl * ease(joint.x + 5, joint.x - 6, x)
            let bent = joint + (p - joint).rotated(angle)
            let offset = (bent - root).rotated(swing * ease(root.x + 4, root.x - 6, x))

            return root + pt(offset.x * projection, offset.y)
        }
    }

    let fold: Double
    let little, ring, middle, index: Bend
    private let carry: Double

    init(_ amount: Double, carry: Double = 0, pressure: Double = 0) {
        fold = sat(amount)
        self.carry = carry

        // The little finger closes first. As the palm turns to receive the
        // moth, the two far fingers foreshorten and the middle pad rises.
        let outer = ease(0, 0.83, fold)
        let next = ease(0.044, 0.93, fold)
        let support = ease(0.08, 1, fold)
        let near = ease(0.12, 1, fold)
        little = Bend(
            root: pt(-43, 0), joint: pt(-58, -3),
            swing: 0.225 * outer + 0.017 - 0.035 * carry, curl: 0.403 * outer - 0.007 + 0.052 * carry,
            projection: 0.952 - 0.199 * carry)
        ring = Bend(
            root: pt(-47, 4), joint: pt(-65, -2),
            swing: 0.228 * next + 0.023 - 0.071 * carry, curl: 0.37 * next + 0.032 + 0.151 * carry,
            projection: 1 - 0.141 * carry)
        middle = Bend(
            root: pt(-49, 8), joint: pt(-68, 2),
            swing: 0.204 * support + 0.03 + 0.195 * carry - 0.033 * pressure,
            curl: 0.31 * support - 0.007 - 0.145 * carry, projection: 1 + 0.086 * carry)
        index = Bend(
            root: pt(-45, 13), joint: pt(-62, 11),
            swing: 0.183 * near - 0.031 + 0.019 * carry, curl: 0.39 * near - 0.021 - 0.093 * carry,
            projection: 0.936 + 0.01 * carry)
    }

    func thumb(_ x: Double, _ y: Double) -> CGPoint {
        let joint = pt(-28, 6)
        let weight = ease(-19, -48, x)
        let angle = (fold - 0.18) * 0.24 + carry * 0.108
        let shift = pt(2.21 + 0.91 * carry, -0.53 - 0.86 * carry)

        return joint + (pt(x, y) - joint).rotated(angle * weight) + shift * weight
    }

    var ringTip: CGPoint { ring(-78.9, -15.63) }

    // This edge is both the drawn finger pad and the moth's perch.
    var pad: Finger.Edge {
        Finger.Edge(start: middle(-90.27, -10.1), control: middle(-87.53, -13.4), end: middle(-80.91, -10.15))
    }
}

extension Canvas {
    func openPalm(_ palm: Palm, sleeve: Bool = false, warmth: Double = 0) {
        context.setLineJoin(.round)
        context.setLineCap(.round)
        palmBase(palm)
        ringFinger(palm)
        middleFinger(palm)
        indexFinger(palm)
        if warmth > 0 {
            shape(.wine.alpha(0.19 * warmth), -46, -2.4) {
                quadTo(-29, -8, -16.7, -11.4)
                quadTo(-31.7, 0.84, -46, -2.4)
            }
        }
        nearThumb(palm)
        if sleeve {
            closeSleeve(palm.fold)
            wristCuff()
        }
    }

    // Use the same contour for the palm's fill and the outline that runs
    // from the index finger under the thumb to the wrist.
    private func palmHeel(_ index: Palm.Bend) {
        cubicTo(index(-60.1, 15.8), index(-55.2, 17.4), index(-49.7, 19.3))
        quadTo(pt(-43.9, 21.85), pt(-39, 20.63))
        cubicTo(pt(-28, 17.83), pt(-12.3, 10.23), pt(4.8, 11.7))
    }

    private func palmBase(_ palm: Palm) {
        let little = palm.little
        let far = {
            self.cubicTo(pt(-6.1, -10.25), pt(-12.4, -15.6), pt(-22.2, -13.1))
            self.cubicTo(pt(-31.2, -11.6), pt(-38.1, -5.61), little(-45.8, -4.2))
            self.quadTo(little(-50.9, -4.12), little(-55.8, -5.6))
            self.cubicTo(little(-62.7, -7.93), little(-65.3, -14.03), little(-70.1, -13.64))
            self.cubicTo(little(-73.9, -13.25), little(-74, -10.17), little(-71.3, -7.1))
            self.cubicTo(little(-68.72, -3.93), little(-65.1, 0.38), little(-61.2, 1.94))
            self.quadTo(little(-55.28, 4.31), little(-48, 4.6))
        }
        shape(.skin, 4.8, -11.5) {
            far()
            lineTo(palm.index(-62.9, 14.6))
            palmHeel(palm.index)
        }
        path(.plum, 0.69, 4.8, -11.5, far)
        shape(.flush, little(-70.5, -10.6)) {
            quadTo(little(-61.1, -4.2), little(-55.2, -2.3))
            cubicTo(little(-52, -1.52), little(-50.18, -2.33), little(-47.72, -2.12))
            quadTo(-42.3, 0.76, -37.6, 0.2)
            cubicTo(-32, 0.6, -24.5, -8.1, -18.2, -9.3)
            quadTo(-31.5, -1.8, -22.6, 10.5)
            lineTo(-45, 12.5)
            lineTo(little(-63, -0.7))
        }
        shape(.rose.alpha(0.59), little(-65.1, -5.8)) {
            quadTo(little(-56.92, -0.2), little(-47.5, 1.5))
            quadTo(little(-55.16, 4.71), little(-62.41, 0.15))
        }
    }

    private func ringFinger(_ palm: Palm) {
        let ring = palm.ring
        let ringEdge = {
            self.quadTo(ring(-55.21, 2.23), ring(-61.5, -1.3))
            self.cubicTo(ring(-66.71, -4.38), ring(-72.15, -14.57), palm.ringTip)
            self.cubicTo(ring(-82.11, -16.26), ring(-84.16, -13.86), ring(-81.89, -10.77))
            self.quadTo(ring(-77.4, -5.04), ring(-70, 1.2))
            self.quadTo(ring(-63.7, 6.4), ring(-52.3, 9.5))
        }
        let base = ring(-47.5, 3.8)
        shape(.skin, base, ringEdge)
        stencil(base, ringEdge) {
            shape(.flush, ring(-84.3, -14.5)) {
                quadTo(ring(-79, -10.5), ring(-75.2, -8.9))
                quadTo(ring(-67.5, -1.2), ring(-63.3, 0.82))
                quadTo(ring(-55.6, 3), ring(-47, 2.9))
                lineTo(-46, 13)
                lineTo(ring(-73, 7.2))
                lineTo(ring(-84, -7))
            }
        }
        path(.plum, 0.63, base, ringEdge)

        shape(.ivory.alpha(0.83), ring(-82.29, -13.19)) {
            quadTo(ring(-81.15, -11.09), ring(-77.85, -9.25))
            quadTo(ring(-81.28, -10.57), ring(-82.29, -13.19))
        }
    }

    private func middleFinger(_ palm: Palm) {
        let middle = palm.middle
        let pad = palm.pad
        let middleEdge = {
            self.cubicTo(middle(-53.12, 5.3), middle(-57.87, 4.32), middle(-62.2, 1.8))
            self.quadTo(middle(-66.2, -0.5), middle(-70.9, -4.19))
            self.quadTo(middle(-76.1, -7.84), pad.end)
            self.quadTo(pad.control, pad.start)
            self.cubicTo(middle(-92.53, -7.39), middle(-86.42, -4.91), middle(-80.3, -0.58))
            self.cubicTo(middle(-74.48, 3.89), middle(-70.17, 8.16), middle(-66.5, 9.42))
            self.quadTo(middle(-59.6, 11.6), middle(-49.2, 13.3))
        }

        let web = middle(-47.9, 6.4)
        shape(.skin, web, middleEdge)
        stencil(web, middleEdge) {
            shape(.flush, middle(-90.4, -10.1)) {
                cubicTo(middle(-86, -5.6), middle(-80.5, -5.2), middle(-77.5, -3.2))
                quadTo(middle(-70.7, 2.6), middle(-65.2, 4.8))
                quadTo(middle(-58.9, 8.1), middle(-45, 9.7))
                lineTo(-46, 16)
                lineTo(middle(-72, 12))
                lineTo(middle(-92, -1))
            }
        }
        path(.plum, 0.62, web, middleEdge)

        shape(.ivory.alpha(0.92), middle(-89.81, -9.12)) {
            quadTo(middle(-87.42, -6.92), middle(-84, -5.19))
            quadTo(middle(-89.43, -6.52), middle(-89.81, -9.12))
        }
        shape(.flush, middle(-79.61, -8.52)) {
            quadTo(middle(-79.47, -6.65), middle(-80.55, -5.32))
            quadTo(middle(-80.3, -7.64), middle(-79.61, -8.52))
        }
        shape(.rose, middle(-66.91, -0.15)) {
            quadTo(middle(-68.63, 0.32), middle(-69.62, 1.45))
            quadTo(middle(-67.96, 0.65), middle(-66.91, -0.15))
        }
    }

    private func indexFinger(_ palm: Palm) {
        let index = palm.index
        let knuckle = index(-61.6, 7.72)
        let near = {
            self.quadTo(index(-66.7, 4.1), index(-70.6, 0.84))
            self.quadTo(index(-76.17, -3.42), index(-79.6, -3.9))
            self.cubicTo(index(-84.2, -4.66), index(-88.49, -1.96), index(-85.4, 0.72))
            self.quadTo(index(-81.42, 3.18), index(-76.1, 6.03))
            self.cubicTo(index(-70.36, 9.17), index(-66.56, 13.07), index(-62.9, 14.6))
            self.palmHeel(index)
        }
        let nook = palm.thumb(-46.2, 8.15)
        let finger = {
            self.cubicTo(index(-52.29, 10.46), index(-58.1, 9.9), knuckle)
            near()
        }
        shape(.skin, nook, finger)
        stencil(nook, finger) {
            shape(.flush, index(-86.6, -3.1)) {
                cubicTo(index(-81.6, 1.8), index(-77.3, 2.6), index(-73.9, 4.8))
                quadTo(index(-68.4, 9.52), index(-61.1, 11.6))
                cubicTo(index(-55.8, 13.4), pt(-48.8, 15.6), pt(-37.4, 16.9))
                quadTo(-12.6, 9.31, 6, 10.3)
                lineTo(5, 17)
                lineTo(-45, 28)
                lineTo(index(-79.6, 12.8))
                lineTo(index(-87, 3))
            }

            let shadow = palm.thumb(-55.26, 9.21)
            shape(.rose.alpha(0.57), shadow) {
                quadTo(palm.thumb(-42.5, 11.31), pt(-26.6, 13.42))
                cubicTo(pt(-29.6, 16.83), palm.thumb(-33.14, 18.24), palm.thumb(-37.9, 17.95))
                quadTo(palm.thumb(-50.37, 16.87), shadow)
            }
        }
        path(.plum, 0.69, knuckle, near)
        shape(.plum, index(-61.42, 7.39)) {
            quadTo(index(-57.7, 9.87), index(-50.83, 10.14))
            quadTo(index(-56.6, 10.85), index(-61.81, 8.01))
        }
        shape(.ivory.alpha(0.91), index(-85.76, -1.55)) {
            quadTo(index(-83.15, 0.68), index(-79.1, 2.4))
            quadTo(index(-85.31, 1.44), index(-85.76, -1.55))
        }
        shape(.flush, index(-76.22, -1.9)) {
            quadTo(index(-75.42, -0.56), index(-76.38, 1.05))
            quadTo(index(-76.86, 0.11), index(-76.22, -1.9))
        }
        shape(.rose, index(-61.54, 9.65)) {
            quadTo(index(-63.46, 9.89), index(-64.51, 11.73))
            quadTo(index(-62.9, 10.32), index(-61.54, 9.65))
        }
    }

    private func nearThumb(_ palm: Palm) {
        let p = palm.thumb
        let tip = p(-55.2, 9.46)

        // Contour only where the thumb passes in front of the index.
        // Both ends taper into the thenar eminence.
        let start = p(-26.8, -0.34)
        let rim = {
            self.cubicTo(p(-29.1, 2.21), p(-31.2, 3.65), p(-34.7, 3.29))
            self.cubicTo(p(-40.8, 2.88), p(-51.3, 0.45), p(-54.51, 6.92))
            self.quadTo(p(-55.1, 8.27), tip)
            self.cubicTo(p(-55.23, 11.83), p(-49.8, 12.76), p(-44.47, 14.11))
            self.quadTo(p(-37.1, 15.98), p(-34.15, 15.73))
        }
        let end = p(-34.15, 15.73)
        shape(.skin, start) {
            rim()
            cubicTo(p(-29.37, 15.5), pt(-21, 11.98), pt(-17.62, 9.1))
            lineTo(-12, -6)
            quadTo(pt(-20.9, -8.4), start)
        }
        shape(.flush, tip) {
            cubicTo(p(-55.23, 11.83), p(-49.8, 12.76), p(-44.47, 14.11))
            quadTo(p(-37.1, 15.98), end)
            cubicTo(p(-24.53, 15.5), pt(-15.23, 9.25), pt(-9.25, 2.4))
            cubicTo(pt(-18.2, 8.3), p(-30.45, 11.7), p(-36.43, 11.17))
            cubicTo(p(-45.6, 10.3), p(-50.2, 8.8), tip)
        }
        shape(.plum, start) {
            rim()
            quadTo(p(-30.2, 15.59), p(-26.71, 14.15))
            quadTo(p(-30.3, 16.09), p(-34.1, 16.25))
            quadTo(p(-37.4, 16.72), p(-44.65, 14.85))
            cubicTo(p(-50.4, 13.38), p(-56.05, 12.13), p(-55.88, 9.24))
            quadTo(p(-55.82, 8.22), p(-55.20, 6.68))
            cubicTo(p(-51.7, -0.45), p(-41.0, 2.17), p(-34.63, 2.76))
            quadTo(p(-30.48, 3.2), start)
        }
        shape(.ice.alpha(0.72), p(-32.4, 5.23)) {
            cubicTo(p(-26.9, 3.68), pt(-22.8, -5.9), pt(-15.4, -6.59))
            cubicTo(pt(-22.7, -4.21), p(-24.2, 4.41), p(-32.4, 5.23))
        }
        shape(.rose.alpha(0.60), p(-32.7, 2.2)) {
            quadTo(p(-27.9, -0.76), pt(-23.2, -5.8))
            quadTo(p(-28.2, 2.2), p(-32.7, 2.2))
        }
        inked(.silk, .lead, 0.33, p(-54.8, 9.14)) {
            cubicTo(p(-54.12, 6.25), p(-49.1, 5.22), p(-46.51, 6.16))
            cubicTo(p(-44.71, 6.85), p(-44.68, 9.67), p(-46.52, 11.44))
            cubicTo(p(-48.07, 12.46), p(-52.45, 11.58), p(-54.33, 10.49))
            quadTo(p(-54.96, 10.06), p(-54.8, 9.14))
        }
        path(.glint, 0.49, p(-52.32, 7.94)) { quadTo(p(-50.3, 6.81), p(-48.31, 7.19)) }
        shape(.rose.alpha(0.71), p(-37.2, 4.8)) {
            quadTo(p(-35.75, 7.3), p(-37.1, 9.1))
            quadTo(p(-36.51, 7.7), p(-37.2, 4.8))
        }
    }

    // A foreshortened cuff rolls away from the wrist into two folds.
    private func closeSleeve(_ fold: Double) {
        let drift = 17 * fold
        inked(.silk, .plum, 0.72, 3, -10.7) {
            cubicTo(38, -14, 59, -31 - drift, 93, -47 - drift)
            cubicTo(137, -68 - drift, 164, -36, 217, -51)
            lineTo(249, 129)
            cubicTo(162, 98, 67, 35, 3, 10.4)
        }
        shape(.periwinkle, 5, -8.5) {
            quadTo(26, -9, 77, -37 - drift * 0.61)
            cubicTo(58, -21, 42, 4, 5, -8.5)
        }
        shape(.periwinkle, 9, 7) {
            cubicTo(48, 23, 71, -21, 137, 24)
            quadTo(98, 6, 79, 32)
            quadTo(51, 14, 9, 7)
        }
        path(.shadow, 0.75, 29, 5) { quadTo(52, 4, 71, -14) }
        pendant(5, 14, 0.31, -0.43 + 0.145 * fold)
    }
}
