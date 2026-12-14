import CoreGraphics

// Draw only the lots intersecting the negative. A stable lot number ties
// roofs, antennas, windows and obstruction lights to the same building.
extension Canvas {
    func blocks(
        _ distance: Double, _ y: Double, _ scale: Double, _ ink: Ink, _ lamps: Ink,
        seed: Int = 0, span: Double = 2200
    ) {
        let lot = 177.0
        let left = Int(floor((distance - 450 / scale) / lot))
        let count = Int((span + 750) / scale / lot) + 2
        place(-distance * scale, y, 0, scale) {
            for i in left..<(left + count) {
                let id = seed + i * 131
                let n = 4 + Int(randomUnit(id) * 4)
                let w = Double(n) * 22 + 14
                let h = 150 + floor(randomUnit(id + 1) * 14) * 28
                let x = lot * Double(i) + randomUnit(id + 2) * (lot - w)
                let z = -h

                rect(x, z, w, 1560, ink)
                rect(x + 13, z - 13, 0.48 * w, 15, ink)
                if randomUnit(id + 3) > 0.59 {
                    let m = x + w * 0.74
                    rect(m - 3, z - 89, 6, 96, ink)
                    rect(m - 15, z - 61, 31, 3, ink)
                    rect(m - 15, z - 73, 31, 3, ink)
                    rect(m - 3, z - 91, 6, 7, .red)
                    line(pt(m, z - 55), pt(x + 9, z - 6), 2, ink)
                }
                if lamps.a == 0 { continue }
                let tower = randomUnit(id + 4) < 0.44
                let tint = ink.to(lamps, 0.22)
                for j in 0..<Int(h / 28) {
                    let v = z + 15 + Double(j) * 28
                    if tower {
                        let warm = randomUnit(id + 891 + j) > 0.79
                        rect(x + 8, v, w - 16, 7, warm ? lamps : tint)
                    } else {
                        for k in 0..<n {
                            let a = randomUnit(id * 5 + j * 17 + k)
                            if a < 0.68 { continue }
                            rect(x + 12 + Double(k) * 22, v, 12, 13, a > 0.94 ? lamps : tint)
                        }
                    }
                }

                if tower {
                    for k in 1..<n { rect(x + 5 + 22 * Double(k), z, 4, h, ink) }
                    rect(x + w - 8, z + 36, 12, 96, ink)
                    rect(x + w - 4, z + 40, 4, 80, randomUnit(id + 5) < 0.55 ? .red : tint)
                }
            }
        }
    }

    func moon(_ p: CGPoint, _ r: Double, _ colour: Ink, shadow: Ink? = nil, _ phase: Double = 0) {
        disc(p, r, colour)
        if let shadow {
            circleMask(p.x, p.y, r) {
                for i in 0..<20 {
                    let f = (Double(i) + phase) / 20
                    rect(
                        p.x - r, p.y + r * (0.17 + 0.88 * f), r * 2, (0.002 + 0.036 * f * f) * r,
                        shadow.alpha(ease(0, 0.05, f)))
                }
            }
        }
    }

    func powerLines(_ x: Double, _ y: Double, _ z: Double, _ c: Ink, _ gap: Double = 1340) {
        place(-wrap(x, gap) * z, y, 0, z) {
            for i in -1...Int(2 + 1920 / z / gap) {
                let u = Double(i) * gap
                rect(u - 10, -28, 21, 2150, c)
                rect(u - 89, 0, 178, 10, c)
                rect(u - 78, 62, 156, 9, c)
                line(pt(u - 73, 9), pt(u, 72), 6, c)
                line(pt(u + 73, 9), pt(u, 72), 6, c)
                for j in 0..<4 {
                    let v = Double(j)
                    let a = u + (v - 1.5) * 45
                    let b = j == 0 ? 62 : 0.0
                    rect(a - 6, b - 15, 12, 18, c)
                    path(c, j < 2 ? 4 : 2.5, a, b - 13) {
                        quadTo(a + gap * 0.48, b + 200 + v * 46, a + gap, b - 13)
                    }
                }
                rect(u + 13, 88, 34, 80, c)
                line(pt(u + 30, 88), pt(u + 48, 10), 3, c)
                rect(u - 29, 162, 88, 7, c)
            }
        }
    }

    func streaks(_ t: Double, _ count: Int, _ speed: Double, _ c: Ink, drop: Double = 0.08) {
        for i in 0..<count {
            let s = randomUnit(i * 113 + 3)
            let x = wrap(randomUnit(i * 47) * 2760 - speed * (0.74 + s) * t, 2760) - 390
            let y = wrap(randomUnit(i * 71) * 1400 + speed * t * drop * (0.74 + s), 1400) - 120
            let len = 21 + s * s * 210

            line(pt(x, y), pt(x + len, y - len * drop), 0.8 + 1.9 * s, c.alpha(0.24 + 0.76 * s))
        }
    }

    func night(_ t: Double, _ speed: Double, _ sun: CGPoint, _ radius: Double, dark: Bool = false) {
        gradient(dark ? .coal : .dusk, dark ? .lake : .sky, pt(0, 0), pt(0, 950))
        moon(sun, radius, .red, shadow: (dark ? Ink.dusk : Ink.lake).alpha(0.44))
        let x = t * speed
        blocks(x * 0.17, 804, 0.56, dark ? .dusk : .lake, .frost.alpha(0), seed: 315)
        blocks(x * 0.39, 1150, 1.12, dark ? .navy : .dusk, .frost, seed: 490)
        powerLines(x * 0.62, 448, 0.74, .navy)
        blocks(x * 0.93, 1640, 1.85, .coal, .ivory, seed: 570)
        rect(0, 997, 1920, 83, .coal)
    }
}
