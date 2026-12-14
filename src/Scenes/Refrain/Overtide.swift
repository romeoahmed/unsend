import CoreGraphics

extension Canvas {
    private static let ridgeProfile = (0..<AudioAnalysis.bins).map { i in
        let position = Double(i) / Double(AudioAnalysis.bins - 1) * 2 - 1
        return (x: 2737 * position * abs(position), height: ease(0.11, 0.57, abs(position)))
    }

    // Fold a spectrogram along the track bed. Each row is a cross-section
    // through a different moment of the same stereo take. Draw far to near.
    private func ridge(_ t: Double, _ focus: CGPoint, _ spin: Double, _ release: Double) {
        let f = t - Refrain.overtide[0]
        let focal = 793.0
        let lens = Lens(focus: focus, focal: focal)
        let speed = 1764.0
        let gap = speed / 16
        let travel = f * speed
        let phase = frac(travel / gap)
        let n = AudioAnalysis.bins

        func mid(_ z: Double) -> CGPoint {
            let a = z / 3000
            let w = sin(z * 0.00068 + spin)
            let v = cos(z * 0.00092 + spin)
            return pt(0.36 * z * w * a / (1 + a * a), 172 + 0.16 * z * v * a / (1 + a * a))
        }

        func track(_ z: Double, _ x: Double, _ h: Double = 0) -> CGPoint {
            let o = mid(z)
            return lens.project(o.x + x, o.y - h, z)
        }
        var previous: [CGPoint]?
        let ice = Ink.ivory.to(.lilac, release)
        for row in (0...64).reversed() {
            let index = row - Int(travel / gap)
            let z = gap * (Double(row) + phase)
            if z < 66 { continue }
            let bands = sound.spectrum(t - z / speed)
            let a = 1 - ease(3521, 6711, z)
            let center = mid(z)
            let ridge = Self.ridgeProfile.enumerated().map { i, column in
                let left = bands[max(i - 1, 0)]
                let right = bands[min(i + 1, n - 1)]
                let level = 0.56 * bands[i] + 0.22 * (left + right)
                let height = column.height * (12 + 406 * level * level)

                return lens.project(center.x + column.x, center.y - height, z)
            }
            if let previous {
                let shade = Ink.coal.to(.dusk, 0.19 + 0.69 * (1 - a))
                let body = ridge + previous.reversed()
                polygon(body, shade)
                for i in stride(from: 0, to: n, by: 4) {
                    line(ridge[i], previous[i], max(1, 1612 / z), .lake.alpha(a))
                }
            }
            let tone = index % 8 == 0 ? (index % 16 == 0 ? Ink.red : ice) : .sky
            strip(ridge, min(5, 1.52 + 2026 / z), tone.alpha(0.25 + 0.71 * a))
            previous = ridge
        }
        for side in [-1.0, 1] {
            for (x, w, color) in [(107.0, 18.0, Ink.red), (128, 4, ice), (219, 3, Ink.lilac)] {
                railStrip(color, steps: 48) { depth in
                    let z = 72 + depth * 4.9
                    return (track(z, x * side, 25), track(z, (x + w) * side, 25))
                }
            }
            for j in 0..<12 {
                let z = Double(j) * 441 + wrap(travel, 441)
                if z < 106 { continue }
                let k = focal / z
                let w = 140.0
                let loc = track(z, side * w, 52)
                line(loc, loc + pt(0, 35 * k), 3.9 * k, .ivory)
                star(loc, k * 13, .ivory, -0.3 * spin)
            }
        }
    }

    private func migration(_ t: Double, _ pole: CGPoint, _ departure: Double, _ spin: Double) {
        let f = t - Refrain.overtide[0]
        let s = ease(0.16, 1.34, f)
        let h = 1 - ease(3.57, 4.77, f)
        if s * h <= 0 { return }
        for j in (0...26).reversed() {
            let seed = j * 17
            let a = tau * randomUnit(seed + 3) + spin
            let r = 82 + 877 * randomUnit(seed + 4)
            let scale = 0.14 + randomUnit(seed + 1) * 0.32
            let gravity = cos(f * 4.44 + 8 * a)
            let ratio = 1 - 0.81 * departure
            let tail = pt(r * cos(a), 0.58 * r * sin(a) + 17 * gravity)
            let offset = tail * (ratio * s)
            let x = pole.x + offset.x
            let y = pole.y + offset.y
            let tilt = 0.93 * cos(a) + 0.24 * gravity
            let size = scale * h * s * (1 - 0.81 * departure)

            if x < -148 || x > 2068 || y < -140 || y > 1220 { continue }
            place(x, y, tilt, size) {
                let c: Ink = j % 4 == 0 ? .ivory : (j % 4 == 1 ? .periwinkle : .scarlet)
                moth(0.42 + 1.04 * sin(14.63 * f + 7 * a), 0.31 * gravity, c, 0.39)
            }
        }
    }

    func overtide(_ t: Double) {
        let f = t - Refrain.overtide[0]
        let drops = FinalBeat(t)
        let note = VocalChop(t, Refrain.overtide)
        let flight = snap(0, 1.278, f)
        let last = ease(2.91, 3.882, f)
        let off = ease(3.59, 4.751, f)
        let spin = 2.03 * f + 0.51 * sin(2.53 * f)
        let v = 1 - off
        let hit = 0.61 * note.attack + 0.42 * drops.kick
        let target = pt(960, 540)
        let focus = pt(960 + 136 * sin(2.086 * f) * v, 532 - 163 * flight * v + 58 * cos(2.749 * f) * v)
        let radius = (297 + 48 * hit + 41 * sin(2.46 * f)) * (1 - off) + 834 * off

        gradient(.coal, .dusk, pt(918, 14), pt(1056, 681))
        firmament(t, focus, spin * 0.18, 0.13 + 0.22 * drops.hat, v)
        moon(focus, radius, .ivory, shadow: .iris.alpha(v), frac(f * 51 / 19))
        if v > 0 {
            ring(focus, radius + 27, 3.7, .ivory.alpha(0.86 * v))
            ring(focus, radius + 41 + 18 * drops.hat, 1.53, .red.alpha(v))
            camera(focus, focus, 1.11 + 0.13 * drops.kick, 0.231 * sin(3.09 * f) * v) {
                expose(v) { ridge(t, focus, spin, off) }
            }
            migration(t, focus, off, spin * 0.794)
        }
        let exit = ease(4.317, 5.514, f)
        let winding = 1 - last
        if exit < 1 {
            let bend = cos(3.16 * f)
            let x = 960 + 416 * bend * winding
            let y = mix(319 + 96 * sin(2.48 * f), 532, last)
            let base = pt(x, y)
            let spread = mix(0.57 + 0.096 * hit, 1.13 + 0.082 * drops.clap, last)
            let r = box(-437, -193, 874, 386)
            let z = spread * (1 + 7.9 * exit * exit)
            let a = 0.22 * sin(3.012 * f) * winding + 0.051 * bend + 0.78 * exit
            let ink = Ink.red.to(.wine, last)

            place(base, a, z) {
                let tilt = (note.index.isMultiple(of: 2) ? -1.0 : 1.0)
                let shear = 0.32 * tilt * note.attack
                context.concatenate(CGAffineTransform(a: 1, b: 0, c: shear, d: 1, tx: 0, ty: 0))
                let shift = 17 * winding + 11 + 12 * drops.clap
                for j in [3.0, 2, 1] {
                    let box = r.offsetBy(dx: tilt * j * shift, dy: j * shift * 0.71)
                    contour("YOU", .headline, box, .coal.alpha(v), 7)
                    contour("YOU", .headline, box, .ivory.alpha(v), 3.3)
                }
                contour("YOU", .headline, r, .coal, 16 * (1 - exit))
                title("YOU", .headline, r, ink)
                stencil("YOU", .headline, r) {
                    for i in 0...5 {
                        let q = Double(i)
                        let k = wrap(f * 395 + q * 93, 519) - 286
                        rect(-532, k, 1091, 2.3 + 8 * drops.hat, .scarlet)
                    }
                }
            }
        }
        let air = (1 - snap(2.441, 3.92, f))
        if air > 0.001 {
            let a = sin(f * 2.69)
            let x = 960 - 439 * flight * cos(3.16 * f) * air
            let y = 527 + flight * air * (154 + 83 * a)
            let k = 5.76 - 4.672 * flight + 0.128 * drops.clap * flight
            let roll = sin(f * 4.31) * flight * 0.381

            place(x, y, roll, k * air) {
                moth((0.51 + 0.731 * sin(f * 15.3)) * snap(0, 0.38, f), 0.25 * flight * a, .red, 0.42)
            }
        }

        // The counter of the O becomes a moon, then a signal lens.
        let shutter = ease(4.12, 5.46, f)
        if shutter > 0 {
            let outer = target + pt(7, -9) * (1 - shutter)
            let pupil = 28 + 1289 * shutter * shutter
            disc(outer, pupil, .coal)
            circleMask(outer.x, outer.y, pupil) {
                let run = snap(4.99, 5.89, f)
                let r = mix(407, 118, run) + 17 * drops.clap
                let lev = ease(4.49, 5.571, f)
                let ink = Ink.red.to(.wine, 0.3 * run)
                let hit = 1 - ease(5.54, 5.95, f)
                let ringRadius = r * (0.31 + 0.69 * lev) * ease(4.432, 4.712, f)
                disc(960, 540, ringRadius, ink)
                ring(960, 540, ringRadius + 28, 2.5, .pearl.alpha(0.8 * hit * lev))
                star(target, ringRadius * (0.64 + 0.14 * drops.hat) * hit, .glint, 2.42 * f)
                let rays = ease(5.194, 5.326, f) * hit
                if rays > 0 {
                    for i in 0..<57 {
                        let a = Double(i) * 2.399
                        let age = frac(randomUnit(i) + 2.183 * f)
                        let r = 141 + (154 + 811 * age) * hit
                        let p = target + dir(a) * r
                        let l = 7 + 87 * drops.hat + 43 * (1 - age)

                        line(
                            p, p + dir(a) * l, min(5, 1.13 + 3.9 * randomUnit(i)),
                            .ice.alpha(rays * (1 - age))
                        )
                    }
                }
            }
        }
    }
}
