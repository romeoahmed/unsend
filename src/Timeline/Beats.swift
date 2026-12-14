import Darwin

// The sharp upper melody anticipates alternating kicks. Each two-second
// cycle ends with a close pair, then a gap before the next attack.
struct InstrumentalBeat {
    static let offsets = [0.125, 0.375, 0.625, 0.875, 1.125, 1.375, 1.625, 1.750]
    private static let accents = [0.64, 0.8, 0.67, 0.94, 0.85, 1, 0.7, 1]
    let age: Double
    let index, serial: Int
    let strike: Double
    let kick: Double

    init(_ t: Double) {
        let phase = wrap(t - Score.down, 2)
        let current = Self.offsets.lastIndex { $0 <= phase }

        // Until the first attack, let the previous bar's last note decay.
        index = current ?? Self.offsets.count - 1
        age = phase - Self.offsets[index] + (current == nil ? 2 : 0)
        let bar = Int(floor((t - Score.down) / 2)) - (current == nil ? 1 : 0)
        serial = bar * Self.offsets.count + index
        strike = exp(-18 * age) * Self.accents[index]
        kick = Score.pulse(t)
    }
}

// Three clipped vowels anticipate the kick. A lighter fourth attack
// and the intervening chops drive the printer teeth.
struct PrintBeat {
    let voice, tooth, kick: Double

    init(_ t: Double) {
        let f = wrap(t - Score.down, 2)
        voice =
            Score.hit(f, 0.472, 12) * 0.81 + Score.hit(f, 0.971, 11) + Score.hit(f, 1.469, 13) * 0.72
            + Score.hit(f, 1.718, 15) * 0.45
        tooth = Score.pulse(t, phase: 0.182, interval: 0.25, fall: 19)
        kick = Score.pulse(t, fall: 10)
    }
}

// The two-second figure starts with a quiet attack. Times here are
// offsets from the cut to the moon, including the delayed bass drum.
struct EchoBeat {
    let bloom, low: Double

    init(_ t: Double) {
        let phrase = wrap(t - Echo.sea, 2)
        bloom =
            0.59 * Score.hit(phrase, 0.149, 4.83)
            + 0.85 * Score.hit(phrase, 0.618, 5.26)
            + Score.hit(phrase, 0.874, 3.41)
        low = Score.pulse(t, phase: 128.547, interval: 2, fall: 4.63)
    }
}

// At the end of the last refrain the low drum drops out. Only the upper
// notes of the recorded pattern keep firing. The last one is cut short.
struct FinalBeat {
    static let hats = [0.302, 0.427, 0.547, 0.632, 0.802, 0.927]
    static let last = 175.632
    let hat, clap, kick: Double

    init(_ t: Double) {
        let second = floor(t)
        let phase = frac(t)
        var loudest = 0.0
        for offset in Self.hats {
            let onset = second + (offset <= phase ? 0 : -1) + offset
            if onset <= Self.last { loudest = max(loudest, Score.hit(t, onset, 21)) }
        }
        hat = loudest
        clap = Score.hit(t, min(175.547, 0.547 + floor(t - 0.547)), 10.37)
        kick = Score.hit(t, min(172.557, 0.062 + floor((t - 0.062) * 2) / 2), 9.5)
    }
}
