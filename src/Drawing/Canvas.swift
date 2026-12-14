import CoreGraphics

struct Canvas {
    let context: CGContext
    let textCache: TextCache
    let equations: EquationPages
    let take: DecoderTake
    let sound: AudioAnalysis

    func scope(_ draw: () -> Void) {
        context.saveGState()
        draw()
        context.restoreGState()
    }

    func place(_ x: Double, _ y: Double, _ angle: Double = 0, _ zoom: Double = 1, _ draw: () -> Void) {
        place(pt(x, y), angle, zoom, draw)
    }

    func place(_ origin: CGPoint, _ angle: Double = 0, _ zoom: Double = 1, _ draw: () -> Void) {
        scope {
            context.translateBy(x: origin.x, y: origin.y)
            context.rotate(by: angle)
            context.scaleBy(x: zoom, y: zoom)
            draw()
        }
    }

    func mirror() { context.scaleBy(x: -1, y: 1) }

    func mask(_ r: CGRect, _ draw: () -> Void) {
        scope {
            context.clip(to: r)
            draw()
        }
    }

    func fill(_ ink: Ink) { context.setFillColor(red: ink.r, green: ink.g, blue: ink.b, alpha: ink.a) }

    func pen(_ ink: Ink, _ w: Double) {
        context.setStrokeColor(red: ink.r, green: ink.g, blue: ink.b, alpha: ink.a)
        context.setLineWidth(w)
    }

    func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ c: Ink) {
        fill(c)
        context.fill(box(x, y, w, h))
    }

    func roundedPath(_ r: CGRect, _ radius: Double) -> CGPath {
        let corner = min(radius, r.width / 2, r.height / 2)
        return CGPath(roundedRect: r, cornerWidth: corner, cornerHeight: corner, transform: nil)
    }

    func rounded(_ r: CGRect, _ radius: Double, _ c: Ink) {
        fill(c)
        context.addPath(roundedPath(r, radius))
        context.fillPath()
    }

    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ c: Ink) {
        fill(c)
        context.fillEllipse(in: box(x - rx, y - ry, 2 * rx, 2 * ry))
    }

    func disc(_ center: CGPoint, _ radius: Double, _ ink: Ink) {
        disc(center.x, center.y, radius, ink)
    }

    func disc(_ x: Double, _ y: Double, _ r: Double, _ c: Ink) { oval(x, y, r, r, c) }

    func ring(_ center: CGPoint, _ radius: Double, _ width: Double, _ ink: Ink) {
        ring(center.x, center.y, radius, width, ink)
    }

    func ring(_ x: Double, _ y: Double, _ r: Double, _ w: Double, _ c: Ink) {
        guard r > 0 else { return }
        pen(c, w)
        context.strokeEllipse(in: box(x - r, y - r, 2 * r, 2 * r))
    }

    func line(_ start: CGPoint, _ end: CGPoint, _ width: Double, _ ink: Ink) {
        pen(ink, width)
        context.move(to: start)
        lineTo(end)
        context.strokePath()
    }

    func strip(_ points: [CGPoint], _ width: Double, _ ink: Ink, closed: Bool = false) {
        pen(ink, width)
        context.addLines(between: points)

        // Keep the same end caps at the seam as the other pen strokes.
        if closed, let first = points.first { lineTo(first) }
        context.strokePath()
    }

    func polygon(_ points: [CGPoint], _ ink: Ink) {
        fill(ink)
        context.addLines(between: points)
        context.closePath()
        context.fillPath()
    }

    func shape(_ ink: Ink, _ x: Double, _ y: Double, _ draw: () -> Void) {
        shape(ink, pt(x, y), draw)
    }

    func shape(_ ink: Ink, _ start: CGPoint, _ draw: () -> Void) {
        fill(ink)
        trace(start, draw)
        context.fillPath()
    }

    func path(_ ink: Ink, _ width: Double, _ x: Double, _ y: Double, _ draw: () -> Void) {
        path(ink, width, pt(x, y), draw)
    }

    func path(_ ink: Ink, _ width: Double, _ start: CGPoint, _ draw: () -> Void) {
        pen(ink, width)
        context.move(to: start)
        draw()
        context.strokePath()
    }

    private func trace(_ start: CGPoint, _ draw: () -> Void) {
        context.move(to: start)
        draw()
        context.closePath()
    }

    // Bézier commands take control points first and the endpoint last.
    // Use points for articulated poses and coordinates for fixed artwork.
    func lineTo(_ end: CGPoint) { context.addLine(to: end) }
    func quadTo(_ control: CGPoint, _ end: CGPoint) { context.addQuadCurve(to: end, control: control) }

    func cubicTo(_ first: CGPoint, _ last: CGPoint, _ end: CGPoint) {
        context.addCurve(to: end, control1: first, control2: last)
    }

    func lineTo(_ x: Double, _ y: Double) { lineTo(pt(x, y)) }

    func quadTo(_ a: Double, _ b: Double, _ x: Double, _ y: Double) {
        quadTo(pt(a, b), pt(x, y))
    }

    func cubicTo(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ x: Double, _ y: Double) {
        cubicTo(pt(a, b), pt(c, d), pt(x, y))
    }

    func gradient(_ from: Ink, _ to: Ink, _ start: CGPoint, _ end: CGPoint) {
        guard let gradient = from.gradient(to: to) else { return }
        context.drawLinearGradient(
            gradient, start: start, end: end, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    func inked(_ ink: Ink, _ edge: Ink, _ width: Double, _ start: CGPoint, _ draw: () -> Void) {
        fill(ink)
        pen(edge, width)
        trace(start, draw)
        context.drawPath(using: .fillStroke)
    }

    func inked(_ ink: Ink, _ edge: Ink, _ width: Double, _ x: Double, _ y: Double, _ draw: () -> Void) {
        inked(ink, edge, width, pt(x, y), draw)
    }

    func stencil(_ x: Double, _ y: Double, _ path: () -> Void, _ draw: () -> Void) {
        stencil(pt(x, y), path, draw)
    }

    func stencil(_ start: CGPoint, _ path: () -> Void, _ draw: () -> Void) {
        scope {
            trace(start, path)
            context.clip()
            draw()
        }
    }
}
