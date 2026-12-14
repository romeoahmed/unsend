import CoreGraphics

// One flight stroke per two quarter notes. The shoulder initiates the catch.
// The wrist trails by 68 ms, the outermost finger by another 82 ms.
struct WingBeat {
    let age: Double

    func lift(_ delay: Double) -> Double {
        let u = frac(age - delay)
        let up = ease(0.01, 0.43, u)
        let down = ease(0.48, 0.99, u)
        return up - down
    }

    var recoil: Double { lift(0.236) - lift(0.062) }

    // During the bank the far wing rises into a tall arc. The near
    // wing sweeps backwards until the membrane is seen almost edge-on.
    func joints(far: Bool) -> (root: CGPoint, elbow: CGPoint, wrist: CGPoint, thumb: CGPoint, tip: CGPoint) {
        let offset = far ? 0.028 : 0
        let rise = lift(offset)
        let hand = lift(offset + 0.068)
        let fingertip = lift(offset + 0.150)
        let root = far ? pt(279, 324) : pt(293, 334)
        let elbow = root + dir(far ? -0.42 - 0.745 * rise : -0.238 - 0.445 * rise) * (far ? 127 : 176)
        let wrist = elbow + dir(far ? -0.92 - 0.832 * hand : -0.495 - 0.422 * hand) * (far ? 142 : 171)
        let sweep = far ? 0.031 + 0.122 * fingertip : -0.026 + 0.177 * fingertip
        let span = (far ? 431.0 : 407.0) + 29 * fingertip
        let tip = wrist + dir(sweep) * span
        let thumb = wrist + dir(sweep - 0.296) * 78

        return (root, elbow, wrist, thumb, tip)
    }
}

extension Canvas {
    func soaringWing(_ beat: WingBeat, _ p: Pose, far: Bool) {
        let (root, elbow, wrist, thumb, tip) = beat.joints(far: far)
        let sweep = atan2(thumb.y - wrist.y, thumb.x - wrist.x)
        let colour: Ink = far ? .silk : .ice
        let shell: Ink = far ? .ice : .glint
        let depth: Ink = far ? .shadow : .periwinkle
        let tint: Ink = far ? .periwinkle : .pearl
        let arm = {
            self.quadTo(root.to(elbow, 0.5) + pt(-4, 8), elbow)
            self.quadTo(elbow.to(wrist, 0.59) + pt(15, 11), wrist)
            self.lineTo(thumb)
        }
        let outer = thumb + dir(sweep) * 148
        let end = tip - dir(sweep + 0.986) * 118
        let upper = {
            arm()
            self.cubicTo(outer, end, tip)
        }
        let inner = root + pt(91, 29)
        var fingers = [inner]
        for i in 1...3 {
            let u = Double(i) / 4
            let late = beat.lift(0.079 + 0.105 * u + (far ? 0.028 : 0))
            let reach = far ? 427.0 : 410.0
            let step = ease(0, 1, late)
            let depth = mix(63, 238, step)
            let spread = (far ? 0.104 : 0.267) * (1 - step)
            let reachX = reach * (u - spread * (1 - u))
            let reachY =
                depth * (1.177 - 1.208 * u) - (far ? 53 : 17) * u * (1 - step) + (far ? 22 : 41) * u * step
            fingers.append(wrist + pt(reachX, reachY))
        }
        fingers.append(tip)
        let shape = {
            upper()
            let firmness = beat.lift(0.134)
            self.membrane(fingers) { i, from, to in
                let rib = from - to
                let pull = 0.406 + 0.639 * firmness + 0.078 * sin(tau * beat.age + Double(i))
                return from.to(to, 0.46) + pt(rib.y, -max(36, rib.x)) * pull
            }
        }
        inked(tint, .plum, 2.01, root.x, root.y, shape)
        stencil(root, shape) {
            gradient(depth, far ? .periwinkle : .pearl, wrist, inner.to(tip, 0.69))
            for i in 0..<4 {
                let from = fingers[i]
                let to = fingers[i + 1]
                let rib = wrist.to(thumb, 0.118 * Double(i))
                let mid = from.to(to, 0.5)

                polygon([rib, from, mid.to(wrist, 0.32)], depth.alpha(0.256))
                polygon([rib, mid.to(wrist, 0.48), to], shell.alpha(0.19))
                polygon([from, mid.to(wrist, 0.27), to, mid.to(wrist, 0.38)], shell.alpha(0.31))
                let c = rib.to(from, 0.46) + dir(sweep) * (13 + 9 * Double(i))
                wingRib(
                    rib, c, from, rim: (depth, 9.5), bone: (colour, 5.4), highlight: (shell, 2.1),
                    pulse: sat(p.glow * 1.9 - Double(i) * 0.08), light: .glint.alpha(far ? 0.36 : 0.81))
            }
        }

        for (ink, pen) in [(Ink.plum, 14.8), (tint, 12.4), (colour, 8.3), (shell, 3.4)] {
            path(ink, pen, root.x, root.y, arm)
            let offset = dir(sweep + .pi / 2) * (pen * 0.5)
            let middle = dir(sweep + 2.32) * (pen * 0.36)
            self.shape(ink, thumb.x - offset.x, thumb.y - offset.y) {
                self.cubicTo(outer - offset, end - middle, tip)
                self.cubicTo(end + middle, outer + offset, thumb + offset)
            }
        }

        for (from, to) in [(elbow, wrist), (wrist, thumb)] {
            let angle = atan2(to.y - from.y, to.x - from.x)
            for i in 1...4 {
                let u = Double(i) * 0.195
                let center =
                    to == wrist
                    ? quadratic(elbow, elbow.to(wrist, 0.59) + pt(15, 11), wrist, u) : from.to(to, u)
                place(center, angle) {
                    inked(colour, depth, 1.22, -6, -8) {
                        lineTo(4, -9)
                        lineTo(11, 0)
                        lineTo(4, 9)
                        lineTo(-6, 8)
                        lineTo(-1, 0)
                    }
                    polygon([pt(-4, -7), pt(4, -8), pt(9, 0), pt(-2, -2)], shell)
                }
            }
        }
        place(wrist, sweep * 0.54) {
            inked(shell, .lead, 1.61, -63, 21) {
                quadTo(-41, -13, 2, -13)
                lineTo(17, -5)
                lineTo(11, 9)
                lineTo(-10, 14)
                quadTo(-30, 3, -63, 21)
            }
            polygon([pt(-46, 11), pt(4, -10), pt(9, 7), pt(-10, 12)], tint)
            crystal(0, 1, 8.5, 10.5, .silk)
        }
    }
}
