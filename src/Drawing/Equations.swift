import CoreGraphics
import Foundation

enum Equation: Int, CaseIterable {
    case conjunction = 1
    case threshold, separator, xor, crease, chain, descent
    case embedding, position, score, attention, conditional, softmax, preference
}

enum EquationError: Error {
    case invalidPlate(URL)
    case badPage(Equation)
}

// PDF documents belong to the worker that draws them. Preserve the actual
// outlines at every resolution, including the extreme close-ups of the ticket.
struct EquationPages {
    private let document: CGPDFDocument
    private var pages: [CGPDFPage] = []

    init(_ file: URL) throws {
        guard let pdf = CGPDFDocument(file as CFURL), pdf.numberOfPages == Equation.allCases.count else {
            throw EquationError.invalidPlate(file)
        }
        document = pdf
        for mark in Equation.allCases {
            guard let page = pdf.page(at: mark.rawValue), !page.getBoxRect(.mediaBox).isEmpty,
                !page.getBoxRect(.mediaBox).isInfinite
            else {
                throw EquationError.badPage(mark)
            }
            pages.append(page)
        }
    }
    subscript(_ mark: Equation) -> CGPDFPage { pages[mark.rawValue - 1] }
}

extension Canvas {
    // Keep the ink clear over moving wires and grid lines. The falloff
    // belongs to the scene, without an opaque bounding box around the type.
    func inscription(_ mark: Equation, _ r: CGRect) {
        place(r.midX, r.midY) {
            context.scaleBy(x: r.width * 0.91, y: r.height * 1.74)
            let night = Ink.coal
            if let shade = night.alpha(0.93).gradient(to: night.alpha(0)) {
                context.drawRadialGradient(
                    shade, startCenter: .zero, startRadius: 0.49,
                    endCenter: .zero, endRadius: 1, options: .drawsBeforeStartLocation)
            }
        }
        impression(mark, r, .ivory)
    }

    func impression(_ mark: Equation, _ r: CGRect, _ ink: Ink) {
        guard ink.a > 0 else { return }
        let page = equations[mark]
        let size = page.getBoxRect(.mediaBox)
        let k = min(r.width / size.width, r.height / size.height)
        guard k > 0 else { return }
        scope {
            context.translateBy(x: r.midX, y: r.midY)
            context.scaleBy(x: k, y: -k)
            context.translateBy(x: -size.midX, y: -size.midY)
            context.clip(to: size)
            context.beginTransparencyLayer(in: size, auxiliaryInfo: nil)
            context.drawPDFPage(page)
            context.setBlendMode(.sourceIn)
            fill(ink)
            context.fill(size)
            context.endTransparencyLayer()
        }
    }
}
