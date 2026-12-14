import CoreGraphics

extension Canvas {
    // Move slices of a single shaped line. Using the original advances keeps
    // the letter spacing identical as the pieces settle into one word.
    func pieces(
        _ s: String, _ face: Typeface, _ r: CGRect, _ ink: Ink, _ tracking: Double = 0,
        _ move: (Int, CGRect) -> (offset: CGPoint, roll: Double, scale: Double, alpha: Double)
    ) {
        let line = textCache.line(s, face, tracking)
        let m = line.fit(r)
        for item in line.glyphs {
            let part = item.bounds.applying(m)
            let v = move(item.index, part)
            guard v.alpha > 0 && v.scale > 0 else { continue }
            let p = pt(part.midX, part.midY)
            camera(p, p + v.offset, v.scale, v.roll) {
                context.concatenate(m)
                fill(ink.alpha(v.alpha))
                context.addPath(item.path)
                context.fillPath()
            }
        }
    }

    func word(
        _ s: String, _ face: Typeface, _ r: CGRect, _ c: Ink, _ age: Double, _ rise: Double = 0.13,
        _ track: Double = 0
    ) {
        guard age > 0 else { return }
        let x = snap(0, rise, age)
        mask(box(r.minX - 5, r.minY - 6, r.width + 10, r.height + 12)) {
            title(s, face, r.offsetBy(dx: 0, dy: (1 - x) * (r.height + 5)), c, track)
        }
    }

    func stencil(_ copy: String, _ font: Typeface, _ rect: CGRect, _ body: () -> Void) {
        scope {
            context.addPath(textCache.outline(copy, font, rect))
            context.clip()
            body()
        }
    }

    func contour(_ copy: String, _ font: Typeface, _ rect: CGRect, _ colour: Ink, _ weight: Double) {
        scope {
            pen(colour, weight)
            context.setLineJoin(.round)
            context.addPath(textCache.outline(copy, font, rect))
            context.strokePath()
        }
    }

    func separated(_ copy: String, _ font: Typeface, _ r: CGRect, _ c: Ink, _ offset: CGPoint) {
        for (y, d) in [(0.0, pt(0, 0)), (0.5, offset)] {
            mask(box(r.minX + d.x - 4, r.minY + r.height * y, r.width + 8, r.height * 0.5)) {
                title(copy, font, r.offsetBy(dx: d.x, dy: d.y), c)
            }
        }
    }
}
