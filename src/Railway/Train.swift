import CoreGraphics

enum Train {
    static let coachLength = 1600.0
}

extension Canvas {
    // Seen from the platform, with distances measured between couplers.
    private func coach(_ car: Int, _ dark: Bool) {
        let skin: Ink = dark ? .dusk : .frost
        let band: Ink = dark ? .wine : .red
        let lamp: Ink = dark ? .periwinkle : .ivory
        if car > 0 {
            rect(-38, 40, 95, 311, .coal)
            for i in 0..<6 { rect(-34 + 11 * Double(i), 76, 4, 248, .dusk) }
        }
        rounded(box(0, 0, 1562, 391), 28, skin)
        rect(0, 38, 1562, 220, .coal)
        rounded(box(0, 259, 1562, 121), 8, band)
        rect(0, 279, 1562, 7, .ivory)
        rect(0, 306, 1562, 53, skin)
        rect(2, 359, 1559, 31, .navy)
        rect(39, 390, 1470, 47, .coal)
        for z in [156.0, 1240] {
            for x in [z, z + 128] {
                disc(x, 434, 56, .coal)
                ring(x, 434, 43, 8, .dusk)
                disc(x, 434, 16, .lake)
            }
            rect(z - 48, 408, 224, 27, .navy)
            rect(z - 31, 428, 185, 6, .dusk)
        }

        for i in 0...6 {
            let j = Double(i)
            rect(359 + 124 * j, 397, 118, 41 + 11 * randomUnit(i), .navy)
            rect(364 + 124 * j, 406, 86, 4, .dusk)
        }
        let driver = car == 0
        for x in [177.0, 1091] {
            let h = x + 5
            rounded(box(h, -25, 291, 27), 7, .coal)
            rect(h + 8, -31, 268, 15, .navy)
            for i in 0..<18 { rect(h + 19 + 14 * Double(i), -25, 7, 13, .dusk) }
        }
        if car % 2 == 1 {
            rect(510, -13, 511, 17, .coal)
            for i in 0...4 { rect(531 + 109 * Double(i), -26, 24, 18, .navy) }
            strip([pt(598, -29), pt(944, -84), pt(751, -140)], 11, .coal)
            strip([pt(671, -30), pt(976, -84), pt(795, -135)], 4, .navy)
            line(pt(655, -142), pt(899, -142), 9, .coal)
        }
        for i in 0...7 {
            let x = 56 + Double(i) * 184
            let door = i == 1 || i == 6
            if door {
                rect(x - 2, 24, 174, 347, .coal)
                for j in 0...1 {
                    let u = x + 3 + 83 * Double(j)
                    rect(u, 29, 78, 331, skin)
                    rounded(box(u + 7, 70, 63, 154), 9, .coal)
                    rounded(box(u + 12, 77, 53, 139), 6, lamp)
                    rect(u, 259, 77, 46, band)
                    rect(u, 279, 77, 7, .ivory)
                    rect(u + 28, 239, 14, 3, .coal)
                }
                rect(x + 68, 261, 28, 11, .coal)
                continue
            }

            let r = box(x, 68, 162, 143)
            rounded(r.insetBy(dx: -5, dy: -5), 17, .navy)
            roundMask(r, 11) {
                rect(x, 68, 162, 143, lamp)
                rect(x, 67, 162, 24, .lilac)
                rect(x, 76, 162, 7, .glint)
                let m = car * 11 + i
                rect(x + 21, 76, 4, 135, .lake)
                rect(x + 73, 76, 6, 135, .lake)
                if !driver || i > 0 {
                    for j in 0...2 {
                        let q = m * 31 + j
                        if randomUnit(q) < 0.38 { continue }
                        let a = x + 24 + Double(j) * 54
                        let y = 142 + 30 * randomUnit(q + 17)
                        let c: Ink = randomUnit(q + 43) > 0.72 ? .violet : .dusk
                        oval(a, y, 17, 22, c)
                        rounded(box(a - 24, y + 18, 52, 76), 15, c)
                    }
                    rect(x, 192, 162, 21, .navy)
                }
                polygon(
                    [pt(x + 62, 68), pt(x + 118, 68), pt(x + 36, 216), pt(x - 23, 216)],
                    .glint.alpha(0.31))
            }
        }
        if !dark {
            title(car == 0 ? "NIGHT EXPRESS" : "SLEEPWALKER", .label, box(633, 315, 255, 32), .coal, 0.143)
            text("01  /  54", .serial, 20, 1495, 340, .coal, 1)
        }
        if driver {
            shape(.coal, 67, 1) {
                quadTo(-99, -3, -164, 138)
                lineTo(-253, 320)
                quadTo(-269, 380, -207, 407)
                lineTo(80, 406)
            }
            shape(skin, 57, 2) {
                quadTo(-87, -4, -145, 133)
                lineTo(-215, 287)
                lineTo(58, 319)
            }
            shape(.navy, 63, 34) {
                quadTo(-56, 29, -122, 150)
                lineTo(-172, 251)
                lineTo(63, 253)
            }
            shape(.sky, 27, 74) {
                quadTo(-48, 73, -107, 165)
                lineTo(-139, 220)
                lineTo(27, 209)
            }
            polygon([pt(-90, 149), pt(-52, 93), pt(11, 75), pt(-72, 216), pt(-130, 222)], .pearl)
            polygon([pt(-217, 257), pt(73, 260), pt(73, 306), pt(-239, 312)], band)
            rect(-176, 284, 231, 4, .ivory)
            polygon([pt(-232, 312), pt(72, 305), pt(72, 357), pt(-246, 366)], skin)
            oval(-202, 333, 34, 16, .coal)
            oval(-212, 332, 23, 9, .glint)
            rect(-213, 381, 291, 12, .navy)
        }
    }

    func train(
        front: Double, top: Double, scale: Double, cars: Int = 8,
        dark: Bool = false
    ) {
        let start = max(0, Int(floor((-front / scale - Train.coachLength) / Train.coachLength)))
        let end = min(cars, Int(ceil(((2040 - front) / scale + 296) / Train.coachLength)))
        if start >= end { return }
        for car in (start..<end).reversed() {
            place(front + Double(car) * scale * Train.coachLength, top, 0, scale) {
                coach(car, dark)
            }
        }
    }

    // Head-on elevation. The broad windshield reflects a passing wire.
    func cab(_ t: Double, _ name: String = "UNSENT", _ lamps: Double = 1) {
        rounded(box(-313, -278, 626, 580), 94, .coal)
        rounded(box(-296, -269, 592, 543), 81, .frost)
        rounded(box(-281, -248, 562, 315), 59, .coal)
        rect(-290, -28, 580, 112, .coal)
        for side in [-1.0, 1.0] {
            scope {
                if side < 0 { mirror() }
                let r = box(67, -173, 193, 206)
                roundMask(r, 27) {
                    gradient(.dusk, .lake, pt(96, -169), pt(187, 43))
                    let u = wrap(t * 326, 435) - 13
                    scope {
                        if side < 0 {
                            context.translateBy(x: 327, y: 0)
                            mirror()
                        }
                        polygon(
                            [pt(u, -200), pt(u + 63, -200), pt(u - 48, 40), pt(u - 138, 40)],
                            .lilac.alpha(0.71))
                    }
                    line(pt(83, 12), pt(213, -52), 7, .coal)
                    line(pt(147, -34), pt(229, -66), 6, .coal)
                    rect(56, 6, 220, 39, .navy)
                }
                rect(184, -290, 47, 19, .coal)
                rect(113, 254, 123, 62, .navy)
                rounded(box(164, 114, 106, 68), 19, .coal)
                disc(192, 146, 19, .red)
                disc(235, 146, 26, .glint.alpha(lamps))
                disc(235, 146, 13, .glint)
            }
        }
        rounded(box(-42, -171, 84, 203), 6, .lake)
        rect(-285, 63, 570, 41, .red)
        rect(-278, 193, 556, 22, .red)
        rect(-96, 47, 192, 146, .frost)
        frameLine(box(-55, -180, 110, 412), 6, .coal)
        rect(-44, 101, 88, 81, .navy)
        for i in 0..<6 { rect(-38, 107 + 12 * Double(i), 76, 4, .lake) }
        rect(-76, 238, 152, 61, .coal)
        rect(-42, 269, 84, 29, .navy)
        rect(-240, 293, 480, 29, .coal)
        title(name, .label, box(-143, -231, 286, 44), .ivory, 0.119)
        title("01", .serial, box(192, -224, 43, 28), .red)
        rect(-213, -210, 43, 8, .red)
    }
}
