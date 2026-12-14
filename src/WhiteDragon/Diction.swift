import Darwin

// Shape the mouth from the sung vowels. The jaw anticipates a voiced attack,
// but the lips close on the initial p of "power" and the final m of "I'm".
struct Diction {
    enum Vowel {
        case ah, eh, ee, oh, oo, eye
    }

    var jaw = 0.0
    var round = 0.0
    var spread = 0.0

    init(at t: Double) {
        var total = 0.0
        var opening = 0.0

        func note(_ cue: Double, _ length: Double, _ vowel: Vowel, _ weight: Double = 1) {
            let age = t - cue
            guard age > -0.058 && age < length + 0.061 else { return }
            let u = sat(age / length)
            let strength = bell(-0.058, min(0.12, length * 0.39), length * 0.77, length + 0.061, age) * weight
            let moving = ease(0.31, 0.84, u)
            let pose: (jaw: Double, round: Double, spread: Double)

            switch vowel {
            case .ah: pose = (1.0, 0.02, 0.28)
            case .eh: pose = (0.78, 0, 0.67)
            case .ee: pose = (0.44, 0, 0.98)
            case .oh: pose = (0.93, 0.67, 0)
            case .oo: pose = (0.57, 0.95, 0)
            case .eye: pose = (1.0 - 0.54 * moving, 0, 0.36 + 0.53 * moving)
            }
            total += strength
            opening += (1 - opening) * strength
            jaw += strength * pose.jaw
            round += strength * pose.round
            spread += strength * pose.spread
        }

        func words(_ marks: [Double], from first: Int = 0, offset: Double = 0) {
            note(marks[first] + offset, 0.31, .ah, 0.53)
            note(marks[first + 1] + offset, 0.48, .oh, 0.86)
            note(marks[first + 2] + offset, 0.64, .eh, 0.94)
            note(marks[first + 3] + offset, 0.31, .eye)
            note(marks[first + 4] + offset, 0.61, .ee, 1)
        }

        func refrain(_ offset: Double) {
            note(Refrain.forget + offset + 0.046, 0.45, .oh)
            note(Refrain.forget + offset + 0.57, 0.69, .eh)
            words(Refrain.lyric, offset: offset)
            for (i, mark) in Refrain.turns.enumerated() {
                note(mark + offset, i == 2 ? 0.42 : 0.60, .oo)
            }
        }
        switch t {
        case 20..<24:
            let m = Score.freeze
            note(m[0] + 0.081, 0.79, .ee)
            note(m[1], 0.31, .ah)
            note(m[2], 0.39, .eh)
            note(m[3], 0.45, .eye)
            note(m[4], 0.62, .ee)
            note(m[5], 0.43, .oo)
        case 24..<32:
            let m = Score.forget
            note(m[0] + 0.064, 0.63, .oh)
            note(m[1], 0.56, .eh)
            words(m, from: 2)
            note(m[7], 0.61, .oo)
            note(m[8] + 0.028, 0.363, .oo, 0.77)
            note(m[9], 0.92, .ee)
        case 40..<48:
            for line in [PowerPhrase.first, .second] {
                note(line.losing, 0.63, .oo)
                note(line.losing + 0.724, 0.53, .ee)
                note(line.power + 0.037, 0.56, .ah)
                note(line.power + 0.507, 0.694, .oh, 0.86)
            }
            note(PowerPhrase.oh, 0.73, .oh)
            note(PowerPhrase.im, 0.31, .eye)

        // The bridge uses short samples. The last pair of "you" sounds
        // recedes faster than the earlier, uncut vowels in the verse.
        case 115..<119:
            for at in VocalChop.first { note(at, 0.31, .eye, 0.79) }
        case 123..<129:
            for at in VocalChop.i { note(at, 0.21, .eye, 0.88) }
            for (i, at) in VocalChop.need.enumerated() {
                if i < 4 { note(at, 0.18, .ee, 0.86) } else { note(at, 0.33, .oo, i == 4 ? 0.86 : 0.64) }
            }
        case 143..<152: refrain(0)
        case 153..<160:
            words(Refrain.second)
            for mark in Refrain.answer { note(mark, 0.56, .oo) }
        case 166..<171:
            for time in Refrain.eclipse { note(time, 0.38, .oo, 0.88) }
        case 175..<185:
            refrain(Refrain.echoDelay)
            for at in Refrain.echoes.prefix(4) { note(at + Refrain.echoDelay, 0.212, .oo, 0.77) }
        default: break
        }

        // Blend whole vowel shapes during a slur so the mouth cannot take
        // the widest smile from one vowel and the fullest pucker from another.
        if total > 0 {
            let scale = opening / total
            jaw *= scale
            round *= scale
            spread *= scale
        }
    }
}

extension Pose {
    mutating func sing(_ strength: Double = 1) {
        let mouth = Diction(at: time)
        lip = mouth.jaw * strength
        roundness = mouth.round * strength
        spread = mouth.spread * strength
    }
}
