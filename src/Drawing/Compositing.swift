import CoreGraphics

extension Canvas {
    func girder(_ lead: Double, _ width: Double, _ slope: Double, _ c: Ink) {
        polygon(
            [pt(lead, -6), pt(lead + width, -6), pt(lead + width + slope, 1087), pt(lead + slope, 1087)], c)
    }

    func pass(
        _ t: Double, _ at: Double, _ duration: Double = 0.33, _ width: Double = 170, _ slant: Double = -108,
        reveal: (Double) -> Void = { _ in }
    ) {
        let f = ramp(at - duration * 0.5, at + duration * 0.5, t)
        let u = mix(1920 + abs(slant) + 50, -width - abs(slant) - 50, f)

        // The vertical join stays inside the slanted post at both ends.
        reveal(min(1920, max(0, u + 0.5 * (width + slant))))
        if f == 0 || f == 1 { return }
        girder(u + width + 10, 13, slant, .coal)
        girder(u, width, slant, .coal)
        girder(u + width * 0.8, 5, slant, .dusk)

        // Keep the stripe inside the steel as it crosses a face.
        girder(u + min(64, width * 0.24), 10, slant, .wine)
    }

    func wipe(
        _ t: Double, _ at: Double, _ duration: Double, _ width: Double, _ slant: Double,
        outgoing: () -> Void, incoming: () -> Void
    ) {
        pass(t, at, duration, width, slant) { split in
            if split > 0 { mask(box(0, 0, split, 1080), outgoing) }
            if split < 1920 { mask(box(split, 0, 1920 - split, 1080), incoming) }
        }
    }

    func camera(
        _ anchor: CGPoint, _ target: CGPoint, _ scale: Double, _ roll: Double = 0, _ content: () -> Void
    ) {
        place(target, roll, scale) {
            context.translateBy(x: -anchor.x, y: -anchor.y)
            content()
        }
    }

    func roundMask(_ r: CGRect, _ radius: Double, _ draw: () -> Void) {
        scope {
            context.addPath(roundedPath(r, radius))
            context.clip()
            draw()
        }
    }

    func circleMask(_ x: Double, _ y: Double, _ radius: Double, _ draw: () -> Void) {
        guard radius > 0 else { return }
        scope {
            context.addEllipse(in: box(x - radius, y - radius, 2 * radius, 2 * radius))
            context.clip()
            draw()
        }
    }

    func cut(_ v: [CGPoint], _ draw: () -> Void) {
        scope {
            context.addLines(between: v)
            context.closePath()
            context.clip()
            draw()
        }
    }

    func fade(_ a: Double, _ draw: () -> Void) {
        guard a > 0 else { return }
        if a >= 1 {
            draw()
            return
        }
        scope {
            context.setAlpha(a)
            draw()
        }
    }

    // Fade a finished plate without revealing occluded edges below it.
    func expose(_ a: Double, _ draw: () -> Void) {
        guard a > 0 else { return }
        if a >= 1 {
            draw()
            return
        }
        scope {
            context.setAlpha(a)
            context.beginTransparencyLayer(auxiliaryInfo: nil)
            draw()
            context.endTransparencyLayer()
        }
    }

    // Fill a composite drawing with one ink after all the overlaps have
    // been resolved. Used for the two receding prints of her gesture.
    func solid(_ ink: Ink, _ draw: () -> Void) {
        scope {
            context.beginTransparencyLayer(auxiliaryInfo: nil)
            draw()
            context.setBlendMode(.sourceIn)
            fill(ink)
            context.fill(context.boundingBoxOfClipPath)
            context.endTransparencyLayer()
        }
    }

    func frameLine(_ r: CGRect, _ w: Double, _ c: Ink) {
        pen(c, w)
        context.stroke(r)
    }

    func cross(_ p: CGPoint, _ r: Double, _ w: Double, _ c: Ink) {
        line(p - pt(r, 0), p + pt(r, 0), w, c)
        line(p - pt(0, r), p + pt(0, r), w, c)
    }

    func arrow(_ start: CGPoint, _ end: CGPoint, _ size: Double, _ c: Ink) {
        let d = end - start
        place(start, atan2(d.y, d.x)) {
            let w = hypot(d.x, d.y)
            let m = w - size
            polygon(
                [
                    pt(0, -size * 0.145), pt(m + 0.56 * size, -size * 0.145), pt(m, -size * 0.70),
                    pt(m + 0.32 * size, -size), pt(w + size * 0.3, 0), pt(m + 0.32 * size, size),
                    pt(m, size * 0.70),
                    pt(m + 0.56 * size, size * 0.145), pt(0, size * 0.145),
                ], c)
        }
    }

    func hatch(
        _ r: CGRect, _ pitch: Double, _ w: Double, _ c: Ink, _ slope: Double = -0.62, _ phase: Double = 0
    ) {
        let dx = r.height * slope
        mask(r) {
            var x = r.minX - max(0, dx) + wrap(phase, pitch) - pitch
            while x < r.maxX - min(0, dx) + pitch {
                context.move(to: pt(x, r.minY))
                context.addLine(to: pt(x + dx, r.maxY))
                x += pitch
            }
            pen(c, w)
            context.strokePath()
        }
    }
}
