import CoreGraphics
import CoreText
import Foundation

enum Typeface: String, CaseIterable {
    case headline = "Futura-CondensedExtraBold"
    case voice = "BodoniSvtyTwoITCTT-BookIta"
    case label = "DINAlternate-Bold"
    case serial = "Menlo-Bold"
}

final class ShapedLine {
    let shaped: CTLine
    let bounds: CGRect
    let width: Double

    init(line: CTLine, bounds: CGRect, width: Double) {
        self.shaped = line
        self.bounds = bounds
        self.width = width
    }

    // Paths stay in type space. The run's original string index survives
    // kerning, italic overhangs and ligatures, including on animated type.
    lazy var glyphs: [(index: Int, path: CGPath, bounds: CGRect)] = {
        var result: [(Int, CGPath, CGRect)] = []
        result.reserveCapacity(CTLineGetGlyphCount(shaped))
        guard let runs = CTLineGetGlyphRuns(shaped) as? [CTRun] else {
            preconditionFailure("Core Text returned a malformed run list.")
        }
        for run in runs {
            // Glyph IDs are local to the actual run font, including fallback runs.
            let attributes = CTRunGetAttributes(run) as NSDictionary
            let runFont = attributes[kCTFontAttributeName] as! CTFont
            let n = CTRunGetGlyphCount(run)
            var glyphs = [CGGlyph](repeating: 0, count: n)
            var points = [CGPoint](repeating: .zero, count: n)
            var indices = [CFIndex](repeating: 0, count: n)
            CTRunGetGlyphs(run, CFRange(), &glyphs)
            CTRunGetPositions(run, CFRange(), &points)
            CTRunGetStringIndices(run, CFRange(), &indices)
            for i in 0..<n {
                var position = CGAffineTransform(translationX: points[i].x, y: points[i].y)
                if let glyph = CTFontCreatePathForGlyph(runFont, glyphs[i], &position) {
                    result.append((indices[i], glyph, glyph.boundingBoxOfPath))
                }
            }
        }

        return result
    }()
    lazy var outline: CGPath = {
        let path = CGMutablePath()
        for glyph in glyphs { path.addPath(glyph.path) }
        return path
    }()

    func fit(_ r: CGRect) -> CGAffineTransform {
        guard bounds.width > 0 && bounds.height > 0 else { return .identity }
        let x = r.width / bounds.width
        let y = r.height / bounds.height
        return CGAffineTransform(
            a: x, b: 0, c: 0, d: -y, tx: r.minX - x * bounds.minX, ty: r.maxY + y * bounds.minY)
    }
}

// Each worker shapes a complete line once. Use the numeric tracking value
// directly so repeated captions need no string formatting or parsing.
final class TextCache {
    private struct Key: Hashable {
        let copy: String
        let typeface: Typeface
        let tracking: Double
    }

    static let em = 128.0
    private var lines: [Key: ShapedLine] = [:]
    private let fonts: [Typeface: CTFont]

    // Core Text silently substitutes a different face for a missing PostScript
    // name. Catch that before fitting the first caption to its printed box.
    init() throws {
        struct MissingFont: Error { let name: String }

        fonts = try Dictionary(
            uniqueKeysWithValues: Typeface.allCases.map { face in
                let font = CTFontCreateWithName(face.rawValue as CFString, Self.em, nil)
                guard CTFontCopyPostScriptName(font) as String == face.rawValue else {
                    throw MissingFont(name: face.rawValue)
                }
                return (face, font)
            })
    }

    func line(_ copy: String, _ face: Typeface, _ track: Double = 0) -> ShapedLine {
        let key = Key(copy: copy, typeface: face, tracking: track)
        if let cached = lines[key] { return cached }

        var attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true
        ]
        attributes[NSAttributedString.Key(kCTFontAttributeName as String)] = fonts[face]
        if track != 0 { attributes[NSAttributedString.Key(kCTKernAttributeName as String)] = Self.em * track }
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: copy, attributes: attributes))
        let rect = CTLineGetBoundsWithOptions(line, [.useGlyphPathBounds])
        let result = ShapedLine(
            line: line, bounds: rect,
            width: CTLineGetTypographicBounds(line, nil, nil, nil) - Self.em * track)
        lines[key] = result
        return result
    }

    // Collect shaped glyph outlines once for the cut-paper mattes. Invert
    // the y axis only after kerning and ligature positioning are complete.
    func outline(_ copy: String, _ face: Typeface, _ r: CGRect) -> CGPath {
        let block = line(copy, face)
        var scale = block.fit(r)
        return block.outline.copy(using: &scale) ?? block.outline
    }
}

extension Canvas {
    func text(
        _ s: String, _ face: Typeface, _ size: Double, _ x: Double, _ baseline: Double, _ ink: Ink,
        _ align: Double = 0, _ track: Double = 0
    ) {
        let t = textCache.line(s, face, track)
        let k = size / TextCache.em
        let transform = CGAffineTransform(a: k, b: 0, c: 0, d: -k, tx: x - k * t.width * align, ty: baseline)
        printLine(t, transform, ink)
    }

    func title(_ s: String, _ face: Typeface, _ r: CGRect, _ ink: Ink, _ track: Double = 0) {
        fit(textCache.line(s, face, track), r, ink)
    }

    func fit(_ t: ShapedLine, _ r: CGRect, _ ink: Ink) {
        printLine(t, t.fit(r), ink)
    }

    private func printLine(_ line: ShapedLine, _ transform: CGAffineTransform, _ ink: Ink) {
        guard ink.a > 0 && transform.a > 0 && transform.d < 0 else { return }
        scope {
            context.concatenate(transform)
            fill(ink)
            context.textMatrix = .identity
            context.textPosition = .zero
            CTLineDraw(line.shaped, context)
        }
    }
}
