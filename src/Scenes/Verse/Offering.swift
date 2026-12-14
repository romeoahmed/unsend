import CoreGraphics

extension Canvas {
    // The same moving edge fills the type and the red ink below it.
    private func tide(_ t: Double, _ level: Double, _ phase: Double, _ amplitude: Double, _ body: () -> Void)
    {
        scope {
            context.move(to: pt(-350, 1650))
            let x = wrap(t * 370 + phase, 836)
            context.addLine(to: pt(-1316 - x, level))
            for i in -1...4 {
                let u = Double(i) * 836 - 480 - x
                cubicTo(u + 210, level - 1.5 * amplitude, u + 590, level + 1.5 * amplitude, u + 836, level)
            }
            lineTo(3090, 1610)
            context.closePath()
            context.clip()
            body()
        }
    }

    func offering(_ t: Double) {
        let cue = Score.pour
        let f = t - cue[0]
        let kick = Score.pulse(t)
        let turn = ease(17.793, 18.14, t)
        let release = ease(18.26, 19.65, t)
        let beat = Score.hit(t, 18.03, 7) + 0.57 * Score.hit(t, 18.78, 10) + 0.4 * Score.hit(t, 19.05, 9)
        let level = 1029 - 486 * snap(0, 1.5, f) + 304 * turn + 370 * release - 47 * kick

        gradient(.coal, .dusk, pt(0, 170), pt(1120, 1070))
        let w = 1740 - (159 + 29 * sin(f * 3.4)) * snap(0, 1.3, f)
        let lettering = { (c: Ink) in
            self.place(960, 514, -0.087 - 0.025 * f, 1 + 0.023 * kick) {
                self.word("POURED", .headline, box(-w / 2, -290, w, 484), c, f, 0.22, -0.009)
            }
        }
        if turn < 1 {
            place(0, -turn * 878) {
                for i in 0..<11 {
                    let y = Double(i) * 29 + 897
                    line(pt(0, y), pt(1920, y - 240), 3, .lake)
                }
                lettering(.ivory)
            }
            tide(f, level - 54, 77, 97) { rect(0, 0, 1920, 1080, .wine) }
        }
        tide(f, level, 0, 84) {
            rect(0, 0, 1920, 1080, .red)
            if turn < 1 {
                place(0, -turn * 878) { lettering(.coal) }
                tide(f, level + 164, -201, 60) { rect(0, 0, 1920, 1080, .wine) }
            }
        }
        if turn < 1 {
            place(1251, 773 + 394 * turn, -0.12) {
                word("all", .voice, box(-127, -110, 245, 170), .ivory, t - cue[1], 0.145)
                word("my", .voice, box(157, -48, 336, 181), .ivory, t - cue[2], 0.119)
            }
        }
        let start = snap(17.863, 18.27, t)
        if start > 0 {
            let h = sin(3 * t) * 12
            place(
                64 + 85 * start - 640 * release, 1392 - 482 * start + 226 * release + h,
                -0.24 + 0.086 * release, 9.28
            ) {
                mirror()
                openPalm(
                    Palm(0.14 + 0.31 * start - 0.41 * release), sleeve: true,
                    warmth: start * (1 - release))
            }
            let glide = ease(19.38, 20.15, t)
            let center = pt(
                529 + 109 * release + 106 * glide, 1248 - 812 * start - 128 * release + h - 17 * beat)
            let size = 1.18 + 0.21 * beat + 0.15 * release - 0.7 * glide
            for i in 0..<12 {
                let x = Double(i)
                let k = frac(f * 0.55 + randomUnit(i))
                let p = center + dir(x * 2.4) * (209 + 277 * k)
                place(p, x * 2.4, 1 - k) { rect(-26, -2.5, 53, 5, .red) }
            }
            place(center, -0.134 + 0.15 * sin(f * 2.2) + glide, size) {
                foldedHeart(1 - start + 0.44 * glide)
            }
            place(0, 0, -0.037) {
                let s = 1 - snap(18.55, 18.884, t)
                word(
                    "HEART", .headline, box(1074 + 3 * release, 164 + 142 * s, 655 + 57 * s, 228 + 71 * s),
                    .ivory, t - cue[3], 0.14, -0.015)
                word("to", .voice, box(1082, 425, 177, 108), .lilac, t - cue[4])
                let z = Score.hit(t, cue[5], 13)
                word(
                    "you", .voice, box(1104 - 61 * z, 569 - 32 * z, 637 + 122 * z, 338 + 64 * z), .red,
                    t - cue[5], 0.125)
            }
        }
    }
}
