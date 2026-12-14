import CoreGraphics

extension Canvas {
    // Each sail's area is proportional to the probability in the recorded take.
    private func letterBoat(
        _ j: Int, _ age: Double, _ t: Double, _ z: Double, _ select: Double, reflected: Bool = false
    ) {
        let ink: Ink = j == 0 ? .red : .pearl
        let prediction = take.predictions[j]
        let on = snap(0, 0.63, age)
        let sway = 0.071 * cos(2.44 * t + Double(j))
        let slide = 0.77 * ease(0.4, 1.81, select)
        let h = 224 * on
        let amount = sqrt(prediction.probability / take.predictions[0].probability)
        let w = 273 * amount
        let height = 229 * amount
        let pennant = 319 * on
        let base = pt(0, -pennant)
        let typeHeight = 89 + 74 * amount
        let labelWidth = [283.0, 266.0, 211.0][j]

        place(0, 0, sway, z) {
            line(pt(0, -18), base, 6.9, .navy)
            line(pt(-2, -18), base + pt(-1, 0), 2.99, .ivory)
            if on > 0.001 {
                place(4, -83, 0, on) {
                    let a = pt(0, -height)
                    let b = pt(w, 0)
                    let c = ink.to(.lake, 0.18)
                    polygon([.zero, a, b], ink)
                    polygon([a, pt(0, -92 * amount), b], c)
                    line(a, b, 2.42, .ivory)
                    line(a, pt(167 * amount, -99 * amount), 4, ink)
                    line(pt(-3, -height), pt(0, 42), 6, .ivory)
                    guard !reflected else { return }
                    let y = -137 + 5 * cos(3.12 * t)
                    place(-85, y, -0.031) {
                        rect(-86, -39, 172, 78, .coal)
                        frameLine(box(-81, -34, 162, 68), 2, .sky)
                        text(prediction.percentage, .label, 45, 0, 15, ink, 0.5)
                    }
                }
                disc(base, 10, .glint)
                let end = base + pt(-78 + 7 * sin(5.22 * t), 18 + 11 * cos(6.1 * t))
                polygon([base, end, base + pt(0, 36)], ink)
            }
            place(0, 0, 0, 1.41) { boat(ink, 0.5 + 0.48 * cos(t * 3.87)) }
            guard !reflected else { return }
            let x = -0.23 * labelWidth * slide
            let y = -101 - h - 0.45 * typeHeight
            if on > 0.01 {
                place(x, y, 0, on) {
                    let dark = Ink.coal
                    rect(-labelWidth / 2 - 26, -typeHeight / 2 - 13, labelWidth + 52, typeHeight + 26, dark)
                    title(
                        prediction.word, .headline,
                        box(-labelWidth / 2, -typeHeight / 2, labelWidth, typeHeight), ink)
                }
            }
        }
    }

    func crossingWater(_ t: Double) {
        let f = t - Echo.boats
        let beat = EchoBeat(t)
        let win = ease(2.38, 3.72, f)
        let shot = ease(3.68, 3.998, f)
        let opening = snap(0, 1.06, f)
        let sky = pt(1041 - 136 * opening, 449 - 217 * win)

        gradient(.coal, .iris, pt(862, 11), pt(811, 752))
        moon(sky, 319 + 118 * win, .ivory, shadow: .iris.alpha(0.31))
        let y = 367 - 116 * win
        place(0, y - 636) {
            blocks(f * 113, 687, 0.46, .dusk, .sky, seed: 1721)
            blocks(f * 199, 717, 0.59, .navy, .lilac, seed: 399)
            powerLines(f * 238, 412, 0.43, .coal)
        }
        mask(box(0, y, 1920, 1090 - y)) {
            gradient(.lake, .coal, pt(1190, y - 22), pt(1103, 1012))
            ripples(f, y, 1038, 930, 1)
            for i in 0...25 {
                let u = Double(i)
                let v = y + u * 3.2 + u * u * 1.04
                rect(0, v, 1920, 3 + u * 0.22, .coal.alpha(0.41))
            }
        }

        let boats = [pt(981, 777), pt(387, 788), pt(1548, 670)]
        for j in [2, 1, 0] {
            let delay = [0.819, 0.11, 0.556][j]
            let start = pt(1330 + 197 * Double(j), 828 - 106 * Double(j))
            let mid = start.to(boats[j], opening)
            let sway = 0.5 + 0.5 * sin(f * 2.56 + Double(j))
            let x = mid.x + (j == 1 ? -774 : (j == 2 ? 824 : 0)) * win + 28 * cos(t * 2.79)
            let q = pt(x, mid.y + 27 * sway - (j == 0 ? 0 : 179) * win)
            let z = [1.02 + 0.09 * win, 0.84, 0.7][j] + 0.014 * beat.bloom
            let st = f - delay
            ripple(q + pt(0, 45 * z), st, 0.68, .lilac)
            ripple(q + pt(0, 45 * z), st - 2, 0.81, j == 0 ? .red : .ivory)
            place(q.x, q.y + 127 * z) {
                context.scaleBy(x: 1, y: -0.68)
                expose(0.3) { letterBoat(j, st, t, z, f - 2.51, reflected: true) }
            }
            place(q) { letterBoat(j, st, t, z, f - 2.51) }
        }

        let u = bell(0.02, 0.39, 2.31, 2.99, f)
        if u > 0 {
            place(324, 135 - 315 * (1 - u), -0.072, 0.71) {
                inscription(.softmax, box(-246, -107, 492, 214))
            }
        }

        // Greedy decoding takes the most probable continuation.
        if win > 0 {
            let r = 813 * (1 - win) + 414
            ring(949, 533, r, 12, .red.alpha(win))
            ring(949, 533, r + 31, 4, .ivory.alpha(win))
            let a = dir(f * 4.17)
            let s = pt(949, 533) + a * r
            star(s, 54, .glint, 0.34 * f)
        }
        if shot > 0 {
            let r = 1252 * shot
            disc(949, 533, r, .red)
            ring(949, 533, r * 0.83, 8, .ivory.alpha(shot))
        }
    }
}
