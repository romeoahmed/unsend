import Darwin

// Times are in seconds on the original ALAC, with subframe precision.
// The hats lead the low end. The two clocks give the cuts a little air.
package enum Score {
    package static let length = 212.0
    static let down = 0.055
    static let beat = 0.5
    static let kick = 0.063
    static let hat = 0.047

    static let platform = 4.052
    static let letter = 8.048
    package static let pour = [16.055, 17.01, 17.57, 18.015, 18.7, 19.12]
    package static let freeze = [20.035, 21.04, 21.565, 22.015, 22.69, 23.425]
    package static let forget = [24.03, 24.88, 25.54, 26.04, 26.70, 27.54, 28.04, 28.805, 29.527, 30.034]
    package static let colour = [31.545, 32.005, 33.01, 33.525, 34.68, 36.81, 37.555]

    // A physical move starts before the transient and settles after it.
    // The rest of the beat stays still. Use pulse or hit for light and type.
    static func swell(_ t: Double, phase: Double = kick) -> Double {
        let age = wrap(t - phase + 0.125, beat) - 0.125
        return bell(-0.116, 0.012, 0.012, 0.249, age)
    }

    static func pulse(
        _ time: Double, phase: Double = kick, interval: Double = beat, fall: Double = 12
    ) -> Double {
        exp(-fall * interval * frac((time - phase) / interval))
    }

    static func hit(_ time: Double, _ cue: Double, _ fall: Double = 13) -> Double {
        time < cue ? 0 : exp(-(time - cue) * fall)
    }
}

// The two side views share their word onsets with the mouth shapes.
// The portrait on “Oh, I’m” occupies the time between them.
package enum PowerPhrase {
    case first, second

    package var losing: Double { self == .first ? 40.035 : 44.025 }
    var power: Double { self == .first ? 41.545 : 45.565 }
    package static let oh = 42.795
    static let im = 43.56
}

// A shot and its animation share an origin even when a wipe starts early.
enum Interlude {
    static let rush = 48.055
    static let relay = 50.055
    static let switchyard = 54.055
    static let fold = 56.055
    static let flight = 60.055
    static let current = 64.055
    static let valley = 68.055
    static let freeFall = 72.055
    static let facade = 80.055
    static let press = 84.055
    static let orrery = 88.055
    static let compartment = 96.055
    static let viaduct = 100.055
    static let wings = 104.055
    static let wonder = 108.055
    static let departures = 110.055
}

enum Echo {
    static let sea = 128.055
    static let boats = 132.055
    static let receipt = 136.055
    static let preference = 140.055
}

package struct VocalChop {
    // Vocal chops have their own clock. The sweep resets on the consonant.
    package static let get = [112.045, 112.526, 113.024, 113.527, 113.775]
    package static let stop = [114.04, 114.529, 115.023, 115.517, 115.78]
    package static let first = [116.044, 116.529, 117.025, 117.523, 117.772]
    package static let you = [118.043, 118.558, 119.047, 119.522, 119.787]
    package static let words = [120.042, 120.539, 121.043, 121.527]
    package static let that = [122.041, 122.549, 123.021, 123.543, 123.792]
    package static let i = [124.038, 124.548, 124.790, 125.026, 125.543]
    package static let need = [126.036, 126.298, 126.542, 126.787, 127.036, 127.544]
    let index: Int
    let age, attack, hat: Double

    init(_ t: Double, _ events: [Double]) {
        let n = events.lastIndex(where: { $0 <= t }) ?? 0
        index = n
        age = max(0, t - events[n])
        attack = exp(-13 * age)
        hat = Score.pulse(t, phase: Score.hat + 0.375, fall: 24)
    }
}

package enum Refrain {
    package static let forget = 144.032
    package static let lyric = [145.551, 146.044, 146.72, 147.536, 148.047]

    // The /t/ consonants belong to the voice. The map and the tunnel cut
    // on the drums, between the first TO and its reply.
    package static let turns = [148.809, 149.509, 150.271, 150.806]
    package static let repeatAt = second[0]
    static let second = [153.55, 154.042, 154.72, 155.522, 156.042]
    package static let answer = [156.801, 157.527, 158.262, 158.808]
    static let stations = [150.089, 150.582, 151.083, 151.582, 152.074, 152.571, 153.079]
    package static let echoes = [151.526, 151.783, 152.047, 152.293, 152.547, 152.792, 153.057]
    package static let replies = echoes.map { $0 + 8 }

    // The four shots share a seven-note figure, each with its own downbeat.
    static let listening = stationRhythm(from: 158.082)
    package static let terminus = stationRhythm(from: 162.079)
    package static let eclipse = stationRhythm(from: 166.081)
    package static let overtide = stationRhythm(from: 170.084)
    package static let echoDelay = 32.0
    package static let release = 176.034

    private static func stationRhythm(from base: Double) -> [Double] {
        stations.map { base + ($0 - stations[0]) }
    }
}

enum Coda {
    static let seat = 184.055
    static let arrival = 192.055
    static let reply = 196.655
    static let pull = 199.58
    static let cut = 208.046
}
