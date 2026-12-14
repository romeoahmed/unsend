// One edit list owns the picture, the chapter marks and the shutter.
// The first frame of a shot is always the first sample on or after its cue.
package struct Shot: Sendable {
    package typealias Wipe = (duration: Double, width: Double, slant: Double)
    package let start: Double
    package let wipe: Wipe?
    package let chapter: String?
    let shutter: Double
    let draw: @Sendable (Canvas, Double) -> Void

    init(
        _ start: Double, _ chapter: String? = nil, shutter: Double, wipe: Wipe? = nil,
        draw: @escaping @Sendable (Canvas, Double) -> Void
    ) {
        self.start = start
        self.wipe = wipe
        self.chapter = chapter
        self.shutter = shutter
        self.draw = draw
    }
}

package enum Edit {
    package static let fps = 60
    package static let frameCount = Int(Score.length * Double(fps))
    package static let motion = 1200..<1893
    static let cover = 326

    package static func firstFrame(at seconds: Double) -> Int {
        Int((seconds * Double(fps)).rounded(.up))
    }

    // Single row for the shell reader and the release inspector.
    package static var timing: String {
        [fps, frameCount, cover, motion.lowerBound, motion.count, AudioAnalysis.sampleRate]
            .map(String.init).joined(separator: "\t")
    }

    package static let shots = [
        Shot(0, "Night Express", shutter: 0.075) { $0.openEye($1) },
        Shot(0.552, shutter: 0.075) { $0.signalIntro($1) },
        Shot(Score.platform, shutter: 0.075, wipe: (0.55, 456, -77)) { $0.platform($1) },
        Shot(Score.letter, shutter: 0.075) { $0.openEnvelope($1) },
        Shot(10.051, shutter: 0.075) { $0.punchTicket($1) },

        Shot(Score.pour[0], "Poured All My Heart", shutter: 0.055) { $0.offering($1) },
        Shot(Score.freeze[0], shutter: 0.067, wipe: (0.24, 396, 13)) { $0.freeze($1) },

        Shot(Score.forget[0], "Forget", shutter: 0.104, wipe: (0.25, 405, -15)) { $0.forget($1, .platform) },
        Shot(Score.forget[3], shutter: 0.083, wipe: (0.275, 304, -108)) { $0.forget($1, .cabin) },
        Shot(Score.forget[6], shutter: 0.092, wipe: (0.25, 298, 84)) { $0.forget($1, .closeUp) },

        Shot(Score.colour[0], "Shapes and Colors", shutter: 0.083) { $0.throughEye($1) },
        Shot(Score.colour[1], shutter: 0.057) { $0.printShapes($1) },
        Shot(Score.colour[4], shutter: 0.094) { $0.overwhelm($1) },
        Shot(Score.colour[5], shutter: 0.066) { $0.iris($1) },

        Shot(PowerPhrase.first.losing, "Losing Power", shutter: 0.057) { $0.losingPower($1, .first) },
        Shot(PowerPhrase.oh, shutter: 0.057) { $0.inhale($1) },
        Shot(PowerPhrase.second.losing, shutter: 0.057) { $0.losingPower($1, .second) },

        Shot(Interlude.rush, "The Switch", shutter: 0.079) { $0.rush($1) },
        Shot(Interlude.relay, shutter: 0.057) { $0.relay($1) },
        Shot(Interlude.rush + 4, shutter: 0.079, wipe: (0.31, 275, -108)) { $0.rush($1) },
        Shot(Interlude.switchyard, shutter: 0.051) { $0.switchyard($1) },

        Shot(Interlude.fold, "Paper Wings", shutter: 0.076) { $0.fold($1) },
        Shot(Interlude.flight, shutter: 0.085) { $0.flight($1, outside: false) },
        Shot(Interlude.flight + 2, shutter: 0.085, wipe: (0.31, 429, -166)) { $0.flight($1, outside: true) },

        Shot(Interlude.current, "Against the Current", shutter: 0.056) { $0.current($1, reverse: false) },
        Shot(Interlude.current + 2, shutter: 0.056, wipe: (0.265, 327, 97)) { $0.current($1, reverse: true) },
        Shot(Interlude.valley, shutter: 0.054) { $0.valley($1) },

        Shot(Interlude.freeFall, "Free Fall", shutter: 0.081) { $0.freeFall($1, .city) },
        Shot(Interlude.freeFall + 2, shutter: 0.066) { $0.freeFall($1, .face) },
        Shot(Interlude.freeFall + 4, shutter: 0.092) { $0.freeFall($1, .tracks) },
        Shot(Interlude.freeFall + 6, shutter: 0.081) { $0.freeFall($1, .palm) },

        Shot(Interlude.facade, "In Other Words", shutter: 0.064) { $0.facade($1) },
        Shot(Interlude.press, shutter: 0.064) { $0.press($1) },
        Shot(Interlude.orrery, "Orbits", shutter: 0.055) { $0.press($1) },

        Shot(Interlude.compartment, "Attention", shutter: 0.055) { $0.compartment($1) },
        Shot(Interlude.viaduct, shutter: 0.076, wipe: (0.405, 742, -165)) { $0.viaduct($1) },
        Shot(Interlude.wings, shutter: 0.06, wipe: (0.39, 673, 119)) { $0.attentionWings($1) },
        Shot(Interlude.wonder, shutter: 0.054) { $0.wonder($1) },
        Shot(Interlude.departures, shutter: 0.049, wipe: (0.34, 574, 133)) { $0.platformBoard($1) },

        Shot(VocalChop.get[0], "The Stutter", shutter: 0.053) { $0.stutter($1) },
        Shot(VocalChop.stop[0], shutter: 0.044) { $0.consonant($1) },
        Shot(VocalChop.first[0], shutter: 0.048) { $0.behindBars($1) },
        Shot(VocalChop.you[0], shutter: 0.048) { $0.destination($1) },
        Shot(VocalChop.words[0], shutter: 0.055) { $0.laundry($1, next: false) },
        Shot(VocalChop.that[0], shutter: 0.055, wipe: (0.34, 491, 89)) { $0.laundry($1, next: true) },
        Shot(VocalChop.i[0], shutter: 0.07) { $0.trace($1) },

        Shot(Echo.sea, "The Next Word", shutter: 0.158) { $0.moonSea($1) },
        Shot(Echo.boats, shutter: 0.137, wipe: (0.36, 428, -113)) { $0.crossingWater($1) },
        Shot(Echo.receipt, "Return to Sender", shutter: 0.067) { $0.receipt($1) },
        Shot(Echo.preference, shutter: 0.079) { $0.preference($1) },

        Shot(Refrain.forget, "To You", shutter: 0.063) { $0.reprise($1) },
        Shot(Refrain.turns[0], shutter: 0.06, wipe: (0.28, 556, -129)) { $0.turnstile($1, false) },
        Shot(Refrain.stations[0], shutter: 0.06) { $0.detour($1) },
        Shot(Refrain.repeatAt, shutter: 0.066) { $0.say($1) },
        Shot(Refrain.answer[0], shutter: 0.06) { $0.turnstile($1, true) },

        Shot(Refrain.listening[0], "Astra", shutter: 0.066) { $0.listening($1) },
        Shot(Refrain.terminus[0], shutter: 0.071) { $0.terminus($1) },
        Shot(Refrain.eclipse[0], shutter: 0.114) { $0.eclipse($1) },
        Shot(Refrain.overtide[0], shutter: 0.074) { $0.overtide($1) },

        Shot(Refrain.release, "Afterimage", shutter: 0.085) { $0.afterimage($1) },
        Shot(Coda.seat, "The Other Seat", shutter: 0.091, wipe: (0.83, 2510, 41)) { $0.otherSeat($1) },
        Shot(Coda.arrival, "Arrival", shutter: 0.074) { $0.arrival($1) },
        Shot(Coda.reply, shutter: 0.096) { $0.answer($1) },
        Shot(Coda.pull, "Last Light", shutter: 0.05) { $0.lastLight($1) },
    ]

    // Each post travels only once. The two strips behind it have live
    // pictures, including the short handles before and after a cut.
    private static let wipes = zip(shots, shots.dropFirst()).compactMap { before, after in
        after.wipe.map { (before: before, after: after, post: $0) }
    }

    static func scene(_ t: Double) -> Shot {
        shots.last(where: { $0.start <= t }) ?? shots[0]
    }

    package static var chapters: String {
        func escape(_ title: String) -> String {
            title.reduce(into: "") { result, character in
                if "=;#\\\n".contains(character) { result.append("\\") }
                result.append(character)
            }
        }

        let entries = shots.compactMap { shot in
            shot.chapter.map { (firstFrame(at: shot.start), $0) }
        }
        var result = ";FFMETADATA1\n"
        let ends = entries.dropFirst().map(\.0) + [frameCount]
        for ((start, title), end) in zip(entries, ends) {
            result += "[CHAPTER]\nTIMEBASE=1/\(fps)\nSTART=\(start)\nEND=\(end)\ntitle=\(escape(title))\n"
        }
        return result
    }

    // The camera allocates these surfaces once per worker.
    package static func sampleCapacity(width: Int) -> Int { width >= 1920 ? 3 : 1 }

    static func transition(at t: Double) -> (before: Shot, after: Shot, post: Shot.Wipe)? {
        wipes.first { abs(t - $0.after.start) < $0.post.duration / 2 }
    }

    // A moving post hides a continuous splice. Only a hard cut can
    // truncate the exposure, even on the frame that straddles the splice.
    package static func samples(_ frame: Int, _ width: Int) -> [Double] {
        let t = Double(frame) / Double(fps)
        guard sampleCapacity(width: width) > 1 else { return [t] }
        let half: Double
        if let (before, after, post) = transition(at: t) {
            let blend = ease(-0.5, 0.5, (t - after.start) / post.duration)
            half = mix(before.shutter, after.shutter, blend) / Double(fps)
        } else {
            let shot = scene(t)
            half = shot.shutter / Double(fps)
            guard shot.start <= t - half, scene(t + half).start == shot.start else { return [t] }
        }
        return [t, t - half, t + half]
    }
}

extension Canvas {
    func frame(_ time: Double) {
        if let (before, after, post) = Edit.transition(at: time) {
            wipe(time, after.start, post.duration, post.width, post.slant) {
                before.draw(self, time)
            } incoming: {
                after.draw(self, time)
            }
        } else {
            Edit.scene(time).draw(self, time)
        }
    }
}
