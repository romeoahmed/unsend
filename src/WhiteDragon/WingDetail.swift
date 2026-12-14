import CoreGraphics

extension Canvas {
    // Follow the trailing edge from the wingtip towards the shoulder.
    func membrane(_ ribs: [CGPoint], bend: (Int, CGPoint, CGPoint) -> CGPoint) {
        for i in ribs.indices.dropLast().reversed() {
            let outer = ribs[i + 1]
            let inner = ribs[i]
            quadTo(bend(i, outer, inner), inner)
        }
    }

    // The moving highlight is a partial stroke on the same quadratic.
    func wingRib(
        _ root: CGPoint, _ control: CGPoint, _ tip: CGPoint,
        rim: (Ink, Double), bone: (Ink, Double), highlight: (Ink, Double),
        pulse: Double = 0, light: Ink = .glint
    ) {
        for (ink, width) in [rim, bone, highlight] {
            path(ink, width, root) { quadTo(control, tip) }
        }
        if pulse > 0 {
            path(light, bone.1, root) {
                quadTo(root.to(control, pulse), quadratic(root, control, tip, pulse))
            }
        }
    }
}
