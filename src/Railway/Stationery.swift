import CoreGraphics

enum TicketPress {
    static let first = 11.055
    static let spacing = 87.0

    static func holes(_ row: Int) -> [Bool] {
        let left = row & 2 != 0
        let right = row & 1 != 0
        return [left, right, left && right]
    }
}

extension Canvas {
    func perforations(_ row: Int) {
        for (i, on) in TicketPress.holes(row).enumerated() {
            let x = Double(i - 1) * 79
            disc(x, 0, 24, on ? .red : .ivory)
            ring(x, 0, 24, 3, on ? .red : .coal)
            if on { disc(x + 2, 4, 17, .coal) }
            if i == 1 { line(pt(x + 41, -35), pt(x + 41, 33), 2, .red) }
        }
    }
}

enum Seal { case star, rosette }

extension Canvas {
    func ticket(punch: Int = 0, shadow: Double = 1) {
        let hole: Ink = .coal
        if shadow > 0 { rounded(box(-628, -283, 1304, 615), 21, .coal.alpha(0.48 * shadow)) }
        rounded(box(-653, -308, 1304, 615), 21, .ivory)
        rect(-628, -281, 1254, 562, .red)
        rect(-617, -270, 1232, 540, .ivory)
        rect(380, -269, 236, 538, .red)
        rect(-615, -269, 980, 88, .red)

        // Half-punches at the ends of the stub share the edge of the stock.
        mask(box(-653, -308, 1304, 615)) {
            for i in -11...11 {
                let v = Double(i) * 24
                rect(363, v - 7, 3, 14, .coal)
                if i % 2 == 0 {
                    disc(-652, v, 9.2, hole)
                    disc(652, v, 9.2, hole)
                }
            }
            disc(365, -308, 27, hole)
            disc(365, 307, 27, hole)
        }

        for i in 0..<4 {
            let x = Double(i / 2) * 1267 - 635
            let y = Double(i % 2) * 582 - 292
            cross(pt(x, y), 12, 1.3, .coal)
        }
        text("NIGHT", .label, 45, -576, -208, .ivory, 0, 0.16)
        text("ONE WAY", .label, 42, 325, -211, .ivory, 1, 0.088)
        title("SLEEPWALKER", .headline, box(-303, -248, 363, 47), .ivory, 0.008)
        line(pt(-339, -252), pt(-339, -201), 3, .ivory)
        line(pt(112, -252), pt(112, -201), 3, .ivory)
        title("I", .headline, box(-532, -123, 63, 230), .coal)
        arrow(pt(-401, 0), pt(-255, 0), 43, .red)
        title("YOU", .headline, box(-151, -128, 466, 238), .coal, -0.009)
        line(pt(-582, 152), pt(319, 152), 3, .coal)
        impression(.conjunction, box(-584, 171, 292, 67), .coal)
        text("Nº  1854", .label, 55, 321, 226, .red, 1, 0.07)
        place(-100, 204) { perforations(punch) }
        place(484, 0, -Double.pi / 2) {
            title("UNSENT", .headline, box(-219, -67, 438, 121), .ivory, 0.009)
            for i in 0..<38 {
                let u = Double(i)
                rect(-222 + 11.9 * u, 87, 1.5 + 7 * randomUnit(i + 87), 25, .ivory)
            }
        }
    }

    func postmark(_ t: Double, _ label: String = "you", _ ink: Ink = .red) {
        let overshoot = Score.hit(t, 0, 22)
        guard t >= 0 else { return }
        place(0, 0, -0.21 + 0.05 * overshoot, 1 + 0.42 * overshoot) {
            for i in -2...2 {
                let y = Double(i) * 36
                path(ink, 5, -499, y) {
                    quadTo(-425, y - 41, -365, y)
                    quadTo(-298, y + 41, -194, y)
                }
            }
            ring(0, 0, 186, 11, ink)
            ring(0, 0, 166, 3.4, ink)
            line(pt(-141, -76), pt(141, -76), 4, ink)
            line(pt(-141, 78), pt(141, 78), 4, ink)
            title(label, .voice, box(-146, -63, 292, 132), ink)
            text("TO", .label, 38, 0, -96, ink, 0.5, 0.17)
            text("01  54", .label, 31, 0, 116, ink, 0.5, 0.08)
            for x in [-116.0, 116] {
                disc(x, 99, 6.5, ink)
                disc(x, -99, 6.5, ink)
            }
        }
    }

    func letter(_ open: Double, _ colour: Ink = .ivory, seal: Seal? = nil, _ insert: () -> Void = {}) {
        let shadow = colour.to(.lake, 0.61)
        let crease = colour.to(.lake, 0.32)

        // One triangular leaf pivots on the fold. Edge-on it is just
        // the crease. The lining goes behind the ticket, the face in front.
        let angle = Double.pi * open
        let foreshortening = cos(angle) / (1 - 0.11 * sin(angle))
        let tip = pt(0, -162 + 226 * foreshortening)
        let left = pt(-296, -162)
        let right = pt(296, -162)

        if foreshortening < -0.002 {
            polygon([left, right, tip], colour)
            polygon([pt(-282, -162), pt(282, -162), tip + pt(0, -12 * foreshortening)], shadow)
        }
        rect(-296, -163, 592, 326, shadow)
        insert()
        polygon([pt(-296, -163), pt(-296, 163), pt(-24, 39)], crease)
        polygon([pt(296, -163), pt(296, 163), pt(16, 39)], crease)
        polygon([pt(-296, 163), pt(0, -27), pt(296, 163)], colour)
        line(pt(-293, 161), pt(-61, 5), 3, shadow)
        line(pt(293, 161), pt(61, 5), 3, shadow)
        if foreshortening > 0.002 {
            let cast = (25 + 44 * sin(angle)) * foreshortening
            polygon([left, right, tip + pt(1, cast)], .coal.alpha(0.19))
            polygon([left, right, tip], colour)
            if let seal {
                // The seal lies on the flap. It goes edge-on with the fold.
                place(0, -162) {
                    context.scaleBy(x: 1, y: foreshortening)
                    switch seal {
                    case .star:
                        strip([pt(-295, 3), pt(0, 227), pt(296, 3)], 7, .ivory)
                        disc(0, 208, 44, .wine)
                        star(pt(0, 208), 37, .ivory, 0.034)
                    case .rosette:
                        disc(0, 201, 40, .wine)
                        ring(0, 201, 34, 1.2, .red)
                        rosette(0, 201, 25, 0.43)
                    }
                }
            }
        }
    }

    func foldedHeart(_ k: Double, shadow: Bool = false) {
        let right: Ink = .scarlet
        for side in [-1.0, 1.0] {
            scope {
                if side < 0 { mirror() }
                let p = pt(213 - 87 * k, -81 - 52 * k)
                let q = pt(143, -156 - 36 * k)
                let a = pt(0, -72 - 22 * k)
                let v = pt(205 - 59 * k, 28 - 42 * k)
                let tip = pt(0, 209)
                let fold = pt(117 - 61 * k, -6)
                let outline = [a, pt(75, -155), q, p, v, tip]

                if shadow {
                    polygon(outline, .wine.alpha(0.22))
                    return
                }
                polygon(outline, side < 0 ? .red : .wine)
                polygon([a, pt(75, -155), q, fold], side < 0 ? right : .red)
                polygon([p, fold, q], side < 0 ? .wine : .scarlet)
                polygon([pt(0, 18), fold, tip], side < 0 ? .red : right)
                polygon([v, fold, tip], side < 0 ? .wine : .red)
                line(pt(0, 18), fold, 1.6, .ivory.alpha(0.47))
            }
        }
    }
}
