import CoreGraphics

extension Canvas {
    // Roll around the forearm. In profile the little finger passes in
    // front of the ring finger, while the thumb travels behind the index.
    func unfurl(_ roll: Double, _ air: Double) {
        let edge = ease(0.04, 0.531, roll)
        let open = ease(0.467, 0.977, roll)
        let nail = 1 - ease(0.43, 0.695, roll)
        let lift = air * (0.046 + 0.097 * open)

        func at(_ a: Double, _ b: Double, _ c: Double) -> Double {
            mix(mix(a, b, edge), c, open)
        }

        func finger(
            _ x: Double, _ y: Double, _ lengths: (Double, Double, Double), _ a: Double, _ b: Double,
            _ c: Double
        ) -> Finger {
            Finger(pt(-x, y), lengths, a, b + lift * 0.32, c + lift)
        }
        let index = finger(
            42.15, at(10.78, 2.47, -4.87), (16.5, 12.3, 11.9),
            at(-0.039, -0.451, -0.192), at(0.073, -0.736, -0.427), at(0.071, -1.045, -0.626))
        let middle = finger(
            41.42, at(3.29, -0.34, 1.83), (19.3, 13.6, 12.61),
            at(-0.115, -0.163, -0.108), at(0.008, -0.432, -0.381), at(0.1, -0.762, -0.598))
        let ring = finger(
            40, at(-4.03, -0.93, 8.7), (17.1, 12.2, 11.42),
            at(-0.121, -0.041, -0.058), at(0.044, -0.29, -0.245), at(0.16, -0.512, -0.519))
        let little = finger(
            36.7, at(-10.72, -1.93, 13.95), (14.6, 10.8, 10.3),
            at(-0.167, 0.064, -0.034), at(-0.109, -0.02, -0.173), at(0.081, -0.196, -0.37))

        let indexWidth = 4.01
        let littleWidth = 3.47
        let inner = index.knuckle(indexWidth)
        let outer = little.knuckle(littleWidth)

        func join(_ a: CGPoint, _ b: CGPoint, _ side: Double) -> (CGPoint, CGPoint) {
            // Hand off both the outline and its tangent as the knuckles cross.
            let blend = ease(-2.8, 2.8, (a.y - b.y) * side)
            let joint = b.to(a, blend)
            let point = pt(-joint.x, joint.y)
            return (point, point - dir(mix(little.proximalAngle, index.proximalAngle, blend)) * 10)
        }
        let (high, start) = join(inner.back.at(0.223), outer.back.at(0.526), -1)
        let (low, finish) = join(inner.pad.at(0.26), outer.pad.at(0.61), 1)

        // The digit on the far side disappears behind the palm before
        // clearing the upper edge. The web is a continuation of its pad.
        let turn = ease(0.196, 0.537, roll)

        func thumb(_ x: Double, _ y: Double, _ v: Double, _ w: Double) -> CGPoint {
            let end = pt(v, w) + pt(0, (6.731 * (1 - open) + lift * 22) * ease(27, 58, v))
            return pt(x, y).to(end, turn)
        }
        let far = thumb(1, 0, 1, -9.32)
        let root = thumb(1, 9.32, 1, 0)
        let tip = thumb(59.48, 21.69, 59.51, -26.44)
        let top = {
            self.cubicTo(thumb(13, 5, 13, -9.4), thumb(26, 9, 13, -10.1), thumb(37, 10.9, 23.12, -15.43))
            self.quadTo(thumb(40, 12.5, 29, -19.58), thumb(48, 14.6, 39.1, -21.53))
            self.cubicTo(thumb(54, 16.1, 46.4, -23), thumb(59.57, 19.19, 57.46, -28.77), tip)
        }
        let heel = {
            self.cubicTo(
                thumb(60.15, 26.04, 60.37, -22.41), thumb(53.8, 22.62, 51.2, -18.87),
                thumb(48, 21.1, 44.33, -15.04))
            self.quadTo(thumb(44, 20.19, 39.6, -13.39), thumb(37.2, 19.1, 34, -8.27))
            self.cubicTo(thumb(24, 17.61, 31.29, -5.23), thumb(16, 10.12, 13, -2.6), root)
        }
        let thumbOutline = {
            top()
            heel()
        }
        shape(.skin, far, thumbOutline)
        path(.plum, 0.77, far, top)
        path(.plum, 0.77, tip, heel)
        stencil(far, thumbOutline) {
            shape(.flush, thumb(34, 12.1, 22, -4.83)) {
                quadTo(thumb(44, 14, 32.61, -8.47), thumb(56, 18.75, 39.76, -16.88))
                quadTo(thumb(45, 17, 36.1, -10.23), thumb(34, 12.1, 32.17, -4.36))
            }
            path(.rose.alpha(open), 0.38, thumb(32, 13, 40.5, -20.5)) {
                quadTo(thumb(32, 13, 39.71, -18.5), thumb(32, 13, 40.9, -17.86))
            }
            let polish = 1 - ease(0.14, 0.359, turn)
            if polish > 0 {
                inked(.silk.alpha(polish), .lead.alpha(polish), 0.47, thumb(53.3, 21.62, 49, -16)) {
                    quadTo(thumb(50.87, 16.8, 47, -21), thumb(53.31, 17.1, 50, -19))
                    quadTo(thumb(58.32, 18.1, 57, -24), thumb(59, 22.4, 56, -22))
                    quadTo(thumb(56.6, 23.76, 53, -19), thumb(53.3, 21.62, 49, -16))
                }
            }
        }

        let web = ease(0.71, 0.98, turn)
        let upper = {
            self.cubicTo(pt(14, -9.3), start.to(pt(25, -7.72), web), high.to(pt(34, -9.18), web))
            if web > 0 { self.quadTo(high.to(pt(35.3, -6.97), web), high) }
        }
        let lower = {
            self.cubicTo(pt(18, 9.19), finish, low)
        }

        // Hide the roots of the four fingers inside the metacarpals.
        let fingerMask = {
            upper()
            self.lineTo(high.x, -61)
            self.lineTo(109, -61)
            self.lineTo(109, 64)
            self.lineTo(low.x, 64)
            self.lineTo(low)
            self.cubicTo(finish, pt(18, 9.19), pt(1, 9.32))
        }
        stencil(1, -9.32, fingerMask) {
            mirror()
            drawFinger(index, indexWidth, nail: nail, joined: true)
            drawFinger(middle, 4.14, nail: nail, joined: true)
            drawFinger(ring, 3.87, nail: nail, joined: true)
            drawFinger(little, littleWidth, nail: nail, joined: true)
        }
        shape(.skin, 1, -9.32) {
            upper()
            cubicTo(high - pt(2.84, -2), low - pt(2.23, 2.3), low)
            cubicTo(finish, pt(18, 9.19), pt(1, 9.32))
        }

        shape(.flush.alpha(0.46 * nail), 18, 1) {
            quadTo(26, 0.48, 34, 1)
            quadTo(27, 1.33, 18, 1)
        }
        path(.plum.alpha(1 - ease(0.52, 0.91, turn)), 0.77, 1, -9.32, upper)
        let side = ease(0.19, 0.496, turn)
        shape(.flush.alpha(side), low) {
            cubicTo(finish, pt(18, 9.19), pt(1, 9.32))
            cubicTo(pt(18, 6.21), finish - pt(0, 2.08), low)
        }
        path(.plum.alpha(side), 0.77, 1, 9.32, lower)
        shape(.rose.alpha(web), 22, -4.71) {
            quadTo(31, -5.42, 35.27, -10.94)
            quadTo(32.67, -8.42, 36.7, high.y + 0.71)
            quadTo(34, -5.47, 22, -4.71)
        }
        shape(.rose.alpha(open), 13, -3) {
            quadTo(20, -3.9, 33, 3.1)
            quadTo(18, -2.9, 13, -3)
        }
        path(.rose.alpha(open), 0.41, 26, 0.51) { quadTo(32, -0.42, 33, -4.69) }
        scope {
            mirror()
            place(0, 0, 0, 0.787) { wristCuff() }
        }
    }
}
