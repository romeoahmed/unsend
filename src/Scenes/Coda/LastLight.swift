import CoreGraphics

// Match the departing train across the cut from the carriage to the wide shot.
extension Coda {
    static let cars = 6
    static let wide = 0.224
    static let close = 4.1

    static func easeIn(_ t: Double) -> Double { ease(2.26, 3.212, t - reply) }
    static func lead(_ t: Double) -> Double { 3491 - 4752 * easeIn(t) }
    static func roof(_ t: Double) -> Double { -297 + 31 * easeIn(t) }
    static let anchor = (lead(pull) - 960) / close

    // The last coupler clears frame left as the high-frequency wash cuts.
    static let speed = (Double(cars) * Train.coachLength + anchor + 960 / wide) / (cut - pull)
}

extension Canvas {
    private func musicCredit(_ t: Double) {
        let a = bell(200.762, 201.389, 203.648, 204.094, t)
        if a > 0 {
            place(202, 327 + 24 * (1 - a)) {
                rect(0, -62, 89 * a, 6, .red.alpha(a))
                title("MUSIC", .label, box(117, -75, 137, 29), .pearl.alpha(a), 0.26)
                title("SLEEPWALKER", .headline, box(0, 0, 727, 144), .ivory.alpha(a), 0.008)
                text("akiaura   ·   LONOWN   ·   STM", .label, 47, 0, 224, .lilac.alpha(a), 0, 0.063)
            }
        }
    }

    func lastLight(_ t: Double) {
        let f = t - Coda.pull
        let z = ease(0.03, 1.529, f)
        let zoom = Coda.close * pow(Coda.wide / Coda.close, z)
        let base = mix(540, 776, z)
        let top = base + (Coda.roof(Coda.pull) - 540) * zoom / Coda.close
        let x = 960 + (Coda.anchor - Coda.speed * f) * zoom
        let track = top + 491 * zoom
        let red = Ink.signalRed
        let dusk = ease(204.37, Coda.cut, t)
        let duskEnd = ease(207.07, Coda.cut, t)
        let pole = pt(1511 - f * 16, 318 + 11 * f + 99 * dusk)
        let radius = 223 - 11 * dusk
        let ink = Ink.coal

        rect(0, 0, 1920, 1080, ink)
        expose(1 - duskEnd) {
            gradient(.coal, .dusk, pt(443, 211), pt(511, 811))
            firmament(f, pole, 0.0231 * f, 0.0045, 0.65)
            moon(pole, radius, red, shadow: .wine)
            for j in 0...4 {
                let u = Double(j)
                let a = wrap(221 * u - 76 * f, 1831) - 671
                let y = 571 + 19 * u
                rect(a, y, 1211 + 43 * u, 3, .lake.alpha(0.52 - 0.063 * u))
            }
            blocks(21 * f, 815, 0.383, .dusk, .sky, seed: 810)
            blocks(43 * f, 920, 0.491, .navy, .red, seed: 1985)
            mask(box(0, track, 1920, 739)) {
                gradient(.navy, .coal, pt(85, track), pt(85, 1080))
                ripples(f, track, pole.x, 341, 0.34)
                for i in 0...20 {
                    let j = Double(i)
                    let u = 0.37 + 0.34 * cos(1.34 * f + 4.51 * j)
                    let len = (141 + 71 * u) * (1 - j / 22)
                    rect(
                        pole.x - 0.41 * len + 20 * cos(j + f), track + 49 + 10 * j, len, 2 + 4 * u,
                        .red.alpha(0.34 * u))
                }
                scope {
                    context.translateBy(x: 0, y: 1.84 * track)
                    context.scaleBy(x: 1, y: -0.84)
                    context.setAlpha(0.097)
                    train(front: x, top: top, scale: zoom, cars: Coda.cars, dark: true)
                }
            }

            // Suspend the wires from the two insulators on each span.
            // The poles rise into view with the deck during the pullback.
            let mastHeight = 232.0
            let y = track - mastHeight
            let span = 1652.0
            let left = 198 - 6 * f

            for i in -1...1 {
                let x = left + Double(i) * span
                if i >= 0 { mast(x, y, mastHeight, .coal) }
                for side in [-1.0, 1.0] {
                    let start = pt(x + side * 21.5, y - 16)
                    let sag = 86 + side * 14
                    path(.coal, side < 0 ? 2 : 3, start) {
                        quadTo(start + pt(span / 2, sag), start + pt(span, 0))
                    }
                }
            }
            rect(0, track, 1920, 28, .coal)
            rect(0, track + 5, 1920, 2, .lake)
            for j in 0...7 {
                let x = Double(j) * 311 - 83
                rect(x, track + 23, 36, 431, .coal)
                polygon([pt(x - 51, track + 21), pt(x + 91, track + 21), pt(x + 21, track + 109)], .coal)
            }
        }

        if t < Coda.cut {
            expose(1 - duskEnd) {
                train(front: x, top: top, scale: zoom, cars: Coda.cars, dark: true)
            }
            musicCredit(t)
        }
        let tail = pt(x + zoom * (Double(Coda.cars) * Train.coachLength - 78), top + 299 * zoom)
        if t > 204.09 { lastPunch(t, tail) }
        rect(0, 0, 1920, 1080, Ink(0).alpha(ease(209.14, 211.37, t)))
    }

    // The perforation leaves the train with the moth. At the last
    // transient the folded wings and their reflection become a single star.
    private func lastPunch(_ t: Double, _ tail: CGPoint) {
        let f = t - 204.09
        let fly = ease(205.36, 207.83, t)
        let crest = sin(.pi * fly)
        let flap = 0.51 + 0.77 * sin(12.8 * f - 2.1 * fly)
        let point =
            cubic(tail, pt(371, 686), pt(877, 197), pt(960, 540), fly)
            + pt(12 * cos(3.6 * f), 34 * sin(5.4 * f)) * crest
        let lift = bell(205.16, 205.87, 207.5, 207.93, t)
        let pin = ease(204.09, 204.64, t)
        disc(tail, 8.7, .red.alpha(pin * (1 - fly)))
        if lift > 0 {
            place(point, 0.72 * sin(5.3 * fly) - 0.83 * cos(.pi * fly), 0.39 * lift) {
                moth(flap, 0.29 * cos(4.29 * f), .scarlet)
            }
        }
        let beat = bell(207.67, Coda.cut, Coda.cut, 208.58, t)
        let focus = ease(207.41, 207.83, t)
        let clear = ease(Coda.cut, 208.7, t)
        let settle = ease(Coda.cut, 210.96, t)
        var eye = Pose(t)
        eye.lid = 1 - ease(209.31, 209.94, t)
        eye.gaze = -1.6 * ease(208.718, 209.305, t)
        eye.reflectedTrain = 0.43 - 2.119 * (t - Coda.cut)
        eye.air = 0.19
        let glint = profileEyeCenter + pt(-0.379 * 11.5, -0.293 * 15.8)
        let iris = point.to(pt(826, 408), clear)
        let scale = 38 - 14 * settle
        expose(clear * 0.44 * (1 - ease(209.21, 211.08, t))) {
            camera(glint, iris, scale, -0.095) { profileHead(eye) }
        }
        let r = (7 + 31 * focus + 261 * beat) * (1 - ease(208.88, 209.36, t))
        if r > 0.01 {
            let highlight = iris + pt(eye.gaze * scale, 0).rotated(-0.095)
            star(highlight, r, .ivory.alpha(pin * (1 - 0.69 * lift)))
            star(highlight, r * 0.34, .red.alpha(focus * (1 - clear)))
        }
    }
}
