import CoreGraphics

// Angles are absolute, measured down from the leftward ray at each joint.
// The projected tip also anchors the mark on the carriage window.
struct Finger {
    let root, middle, distal, tip: CGPoint
    let proximalAngle, middleAngle, distalAngle: Double

    init(
        _ root: CGPoint, _ lengths: (Double, Double, Double), _ proximalAngle: Double, _ middleAngle: Double,
        _ distalAngle: Double
    ) {
        self.root = root
        self.proximalAngle = proximalAngle
        self.middleAngle = middleAngle
        self.distalAngle = distalAngle
        middle = root + pt(-lengths.0, 0).rotated(-proximalAngle)
        distal = middle + pt(-lengths.1, 0).rotated(-middleAngle)
        tip = distal + pt(-lengths.2, 0).rotated(-distalAngle)
    }

    struct Edge {
        let start, control, end: CGPoint

        func at(_ t: Double) -> CGPoint { quadratic(start, control, end, t) }
    }

    func knuckle(_ radius: Double) -> (back: Edge, pad: Edge) {
        let base = pt(0, radius * 1.15).rotated(-proximalAngle)
        let joint = pt(0, radius).rotated(-(proximalAngle + middleAngle) / 2)
        let back = Edge(
            start: root - base, control: root.to(middle, 0.66) - joint, end: root.to(middle, 0.86) - joint)
        let pad = Edge(
            start: root + base, control: root.to(middle, 0.51) + base, end: root.to(middle, 0.84) + joint)
        return (back, pad)
    }
}

extension Canvas {
    func drawFinger(
        _ finger: Finger, _ radius: Double, _ light: Ink = .skin, nail: Double = 1, joined: Bool = false
    ) {
        // Bisect each knuckle angle and taper the two edges independently.
        // The nail follows the rotation of the last phalanx.
        let normal = { (ang: Double) in pt(0, radius).rotated(-ang) }
        let joint = finger.knuckle(radius)
        let root = joint.pad.start - finger.root
        let mid = normal((finger.proximalAngle + finger.middleAngle) / 2)
        let last = normal((finger.middleAngle + finger.distalAngle) / 2) * 0.84
        let end = normal(finger.distalAngle) * 0.67
        let along = pt(1, 0).rotated(-finger.distalAngle)
        let pad = finger.tip + along * (0.85 * radius)
        let outline = {
            self.quadTo(joint.back.control, joint.back.end)
            self.quadTo(finger.middle - mid * 1.09, finger.middle.to(finger.distal, 0.17) - mid)
            self.quadTo(finger.middle.to(finger.distal, 0.39) - mid, finger.distal - last)
            self.quadTo(finger.distal.to(pad, 0.6) - last, pad - end)
            self.cubicTo(finger.tip - end * 0.62, finger.tip + end * 0.42, pad + end)
            self.quadTo(pad.to(finger.distal, 0.5) + last * 0.96, finger.distal + last)
            self.quadTo(
                finger.distal.to(finger.middle, 0.6) + mid * 1.1, finger.middle.to(finger.distal, 0.121) + mid
            )
            self.quadTo(finger.middle + mid, joint.pad.end)
            self.quadTo(joint.pad.control, joint.pad.start)
        }

        let start = joint.back.start
        shape(light, start) {
            outline()
            lineTo(joined ? pt(finger.root.x + 8, finger.root.y * 0.61) : finger.root + pt(9, 0))
        }
        path(.plum, 0.73, start, outline)
        stencil(start, outline) {
            shape(.rose.alpha(0.62), finger.tip) {
                quadTo(finger.distal + last * 0.63, finger.middle + mid * 0.51)
                quadTo(
                    finger.root.to(finger.middle, 0.51) + root * 0.65,
                    finger.root + root * (joined ? 1.09 : 0.25))
                lineTo(finger.root + root * 2)
                lineTo(finger.middle + mid * 2)
                lineTo(finger.distal + last * 2)
                lineTo(finger.tip + end * 2)
            }

            if nail > 0 {
                place(finger.tip, -finger.distalAngle) {
                    inked(.silk.alpha(nail), .lead.alpha(nail), 0.39, 0, -0.39 * radius) {
                        quadTo(1.24 * radius, -0.86 * radius, 1.97 * radius, -0.47 * radius)
                        cubicTo(2.29 * radius, 0.25 * radius, 1.08 * radius, 0.09 * radius, 0, -0.39 * radius)
                    }
                }
            }
        }
        path(.rose, 0.5, finger.middle - mid * 0.54) { quadTo(finger.middle, finger.middle + mid * 0.22) }
    }
}
