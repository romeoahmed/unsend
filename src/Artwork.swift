import CoreGraphics
import Foundation

package enum Subject: String, Sendable {
    case sdr, hdr, study, motion
}

// Share only immutable inputs. A painter owns the mutable Core Text
// cache and PDF document for one camera worker, across all shutter taps.
package struct Artwork: Sendable {
    package typealias Painter = (CGContext, Double) -> Void
    package static let space = Ink.space

    private let take: DecoderTake
    private let sound: AudioAnalysis
    private let subject: Subject

    package init(_ subject: Subject, model: URL, song: URL?, frames: Range<Int>) throws {
        self.subject = subject
        take = try DecoderTake(model)
        sound = try AudioAnalysis(song: song, frames: frames)
    }

    package func painter(_ pages: URL) throws -> Painter {
        let textCache = try TextCache()
        let equations = try EquationPages(pages)
        return { context, time in
            let canvas = Canvas(
                context: context, textCache: textCache, equations: equations, take: take, sound: sound)
            canvas.scope {
                context.beginPath()
                canvas.rect(0, 0, 1920, 1080, .coal)
                switch subject {
                case .study: canvas.study()
                case .motion: canvas.rehearsal(time)
                case .sdr, .hdr: canvas.frame(time)
                }
            }
        }
    }
}
