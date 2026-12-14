import CoreGraphics

extension Canvas {
    // One abutment per token. The pale and scarlet tracks carry the two
    // heads. Cable weight is monotonic in the corresponding attention.
    private func span(_ head: Int, _ row: Int, _ travel: Double, _ pulse: Double) {
        let destination = pt(148 + 203 * Double(row), 680)
        var carriers = [(CGPoint, Double, Ink)]()
        let hue: Ink = head == 0 ? .ivory : .scarlet
        for j in 0...row {
            let a = pt(148 + 203 * Double(j), 680)
            let b = destination
            let weight = take.attention[head][row][j]
            let size = sqrt(weight)
            let w = 2 + 30 * size
            let h = 111 + Double(row - j) * 46 + 80 * Double(head)
            let x = j == row ? 53.0 : 0.0
            let c = a + pt(-x, -h * 1.33)
            let d = b + pt(x, -h * 1.33)
            let curve = { self.cubicTo(c, d, b) }
            let point = cubic(a, c, d, b, travel)
            let z = Ink.lake.to(hue, 0.19 + 0.81 * size)
            path(.coal, w + 6, a.x, a.y, curve)
            path(z, w, a.x, a.y, curve)
            if j != row {
                let count = 2 * (row - j)
                for k in 1..<count {
                    let p = cubic(a, c, d, b, Double(k) / Double(count))
                    line(p, pt(p.x, 678), 1.91, z.alpha(0.73))
                }
            }
            if weight > 0.003 { carriers.append((point, 10 + 25 * size, hue)) }
        }
        for (p, r, c) in carriers {
            let k = r * (1 + 0.17 * pulse)
            disc(p, k + 6, .coal)
            disc(p, k, c)
            star(p, 0.88 * k, .coal, 0.47 * travel)
        }
    }

    private func water(_ t: Double, _ moon: Double, _ intensity: Double) {
        let floor = 827.0
        rect(-420, floor, 2740, 841, .navy)
        for j in 0..<166 {
            let i = j * 619
            let depth = 1 + randomUnit(i) * 382
            let x = wrap(randomUnit(i + 1) * 2774 + t * (147 + depth * 0.8), 2774) - 371
            let y = floor + depth
            let c: Ink = randomUnit(i + 3) > 0.61 ? .dusk : .sky
            let margin = randomUnit(i + 9) * 135 + 22

            rect(x, y, margin, 2.91 + 0.006 * depth, c.alpha(0.37))
            if abs(x - moon + margin * 0.5) < 211 + 86 * sin(depth * 0.01) {
                rect(x, y + 3, margin, 3.1 + 0.009 * depth, .red.alpha(intensity))
            }
        }

        for i in 0..<9 {
            let x = 148 + 203 * Double(i)
            for k in 0..<16 {
                let w = 11 + 23 * randomUnit(i * 17 + k)
                let d = Double(k)
                let u = x + 23 * d / 16 * sin(t * 3.49 + d)
                rect(u - w / 2, 832 + d * (5 + 0.81 * d), w, 3 + randomUnit(k + i) * 8, .coal)
            }
        }
    }

    func viaduct(_ t: Double) {
        let f = t - Interlude.viaduct
        let b = PrintBeat(t)
        let g = f >= 4 ? 0.5 : wrap(max(0, f), 0.5)
        let row = 1 + min(7, Int(max(0, f) * 2))
        let change = row == 1 ? 1 : snap(0, 0.11, g)
        let flow = ease(0, 0.45, g)
        let pan = sin(f * 1.78)
        let moonX = 1407 - 237 * f + 54 * pan
        let parallax = 184 * f + 147 * ease(1.75, 3.85, f)
        let aim = pt(833 + 152 * ease(0.4, 3.16, f) + 29 * pan, 529 - 33 * sin(f * 1.63))
        let ratio = 1.021 + 0.023 * b.voice + 0.08 * cos(f * 1.19)

        rect(0, 0, 1920, 1080, .navy)
        camera(aim, pt(960, 564), ratio, 0.036 * sin(1.8 * f)) {
            gradient(.navy, .iris, pt(914, -55), pt(1087, 889))
            firmament(t, pt(1484, 468), 0.25, 0.008, 0.67)
            moon(pt(moonX, 463), 329 + 19 * b.voice, .wine, shadow: .navy)
            place(-384, 0) {
                blocks(-parallax + 278, 879, 0.694, .lake, .lilac, seed: 923, span: 2872)
                blocks(-parallax * 1.31, 912, 0.71, .dusk, .ivory, seed: 124, span: 2892)
            }
            water(f, moonX, 0.51 + 0.41 * b.voice)
            for x in [-180.0, 2093] { mast(x, 331, 1052, .coal) }
            for j in -2...10 {
                let x = 148 + 203 * Double(j)
                rect(x - 14, 676, 28, 160, .coal)
                rect(x + 9, 704, 7, 127, .lake)
                polygon([pt(x - 78, 701), pt(x + 78, 701), pt(x, 772)], .coal)
                rect(x - 31, 805, 62, 34, .coal)
                rect(x - 29, 808, 59, 8, .sky)
            }

            func cables(_ target: Int, _ travel: Double) {
                span(0, target, travel, b.tooth)
                span(1, target, travel, b.voice)
            }
            fade(1 - change) { cables(row - 1, 1) }
            fade(change) { cables(row, flow) }
            let pos = 148 + 203 * (Double(row - 1) + flow)
            rect(-364, 678, 2727, 29, .coal)
            rect(-364, 683, 2727, 5, .sky)

            // The train and the tracing light pass in opposite directions.
            let front = 1590 - f * 538
            train(front: front, top: 586, scale: 0.181, cars: 10)
            for i in 0..<9 {
                let x = 148 + 203 * Double(i)

                func light(_ r: Int) -> Ink { i == r ? .red : (i > r ? .lake : .ivory) }
                let c = light(row - 1).to(light(row), change)
                disc(x, 680, 29, .coal)
                ring(x, 680, 23, 3, c)
                disc(x, 680, 13, c)
                let token = take.tokens[i].word
                let w = textCache.line(token, .voice).width * 0.45
                rect(x - w / 2 - 19, 707, w + 38, 68, .coal)
                text(token, .voice, 56, x, 754, c, 0.5)
            }
            disc(pos, 680, 18, .glint)
            for i in 0...5 {
                let x = wrap(442 * f + Double(i) * 523, 3138) - 610
                let y = 949 + 68 * sin(f * 3.53 + Double(i))
                line(pt(x, y), pt(x + 321, y - 3), 5, .red)
            }
        }
        if f > 0.16 && f < 1.84 {
            let a = bell(0.16, 0.51, 1.52, 1.84, f)
            let x = 1571 + 703 * (1 - a)
            place(x, 193 + 16 * pan, -0.028) {
                rect(-206, -121, 412, 242, .coal.alpha(0.79))
                rect(-201, -119, 10, 238, .red)
                frameLine(box(-206, -121, 412, 242), 2.5, .sky)
                impression(.score, box(-156, -98, 312, 196), .ivory)
                for x in [-175.0, 175] { bolt(pt(x, 0), 9, .sky, 0.15) }
            }
        }
        pass(t, 102.055, 0.27, 174, 94)
    }
}
