import CoreGraphics

enum FallView { case city, face, tracks, palm }

extension Canvas {
    // A block seen from above. Every lit window is projected with its wall.
    func birdseye(_ t: Double, _ camera: Orbit, _ distance: Double) {
        let lane = 1.54
        let offset = wrap(distance, lane)
        let id = Int(floor(distance / lane))
        rect(0, 0, 1920, 1080, .coal)
        let wall = Ink.dusk

        func quad(_ p: CGPoint, _ q: CGPoint, _ a: CGPoint, _ b: CGPoint) {
            context.addLines(between: [p, q, b, a])
            context.closePath()
        }
        for x in -5...5 {
            for side in [-1.0, 1.0] {
                let across = Double(x) * lane + offset + side * 0.09
                let points = (-5...4).map { camera.project(SIMD3(across, Double($0), -0.22)) }
                strip(points, 6, (x - id) % 3 == 0 ? .red : .violet)
            }
        }

        // Sort the lots by their far corners, then order the walls locally.
        var lots = [(depth: Double, lot: Int, position: SIMD3<Double>)]()
        lots.reserveCapacity(100)
        for j in -5...4 {
            for k in -5...4 {
                let index = (j - id) * 43 + k * 161
                let a = SIMD3<Double>(Double(j) * lane + offset, (Double(k) + 0.5) * lane, -0.22)
                lots.append((camera.view(a).z, index, a))
            }
        }
        lots.sort { $0.depth < $1.depth }
        for lot in lots {
            let id = lot.lot
            let p = lot.position
            let size = 0.299 + 0.36 * randomUnit(id + 20)
            let height = 0.35 + 2.81 * pow(randomUnit(id + 1), 2)
            let lower = [
                SIMD3<Double>(-size, -0.58, 0), SIMD3<Double>(size, -0.58, 0), SIMD3<Double>(size, 0.58, 0),
                SIMD3<Double>(-size, 0.58, 0),
            ].map {
                $0 + p
            }
            let upper = lower.map { $0 + SIMD3<Double>(0, 0, height) }
            let a = lower.map(camera.project)
            let b = upper.map(camera.project)
            let bounds = (a + b).reduce(CGRect.null) { $0.union(box($1.x, $1.y, 1, 1)) }

            if !bounds.intersects(box(-194, -137, 2320, 1360)) { continue }
            for j in 0..<4 {
                let k = (j + 1) % 4
                let u = a[k] - a[j]
                let v = b[j] - a[j]
                if u.x * v.y - v.x * u.y < 0 { continue }
                let shade: Ink = j % 2 == 0 ? .navy : wall
                polygon([a[j], a[k], b[k], b[j]], shade)
                if bounds.width < 17 || height < 0.66 { continue }
                let levels = Int(height / 0.14)
                let lamp: Ink = id % 5 == 0 ? .red : .lilac
                for row in 1...levels {
                    let h = Double(row) * 0.925 / Double(levels)
                    let x = a[j].to(b[j], h)
                    let y = a[k].to(b[k], h)
                    let z = a[j].to(b[j], h - 0.041 / height)
                    let w = a[k].to(b[k], h - 0.041 / height)

                    for col in 0..<6 where randomUnit(id + row * 61 + col * 3) > 0.49 {
                        let left = Double(col) * 0.161 + 0.023
                        quad(x.to(y, left), x.to(y, left + 0.116), z.to(w, left), z.to(w, left + 0.116))
                    }
                }
                fill(lamp)
                context.fillPath()
            }
            let roof = wall.to(.lake, 0.22 + randomUnit(id) * 0.69)
            polygon(b, roof)
            strip(b, 1.41, .coal, closed: true)
            let center = p + SIMD3<Double>(0, 0, height)
            let frame = upper.map { camera.project(center + ($0 - center) * 0.74) }
            strip(frame, 1.5, .navy, closed: true)
            if height > 1.1 {
                let roofBox = upper.map {
                    camera.project(center + ($0 - center) * 0.39 + SIMD3<Double>(0, 0, 0.11))
                }
                polygon(roofBox, .navy)
                let start = camera.project(center)
                let end = camera.project(center + SIMD3<Double>(0, 0, 0.55))
                line(start, end, 3, .coal)
                disc(end, 5 + 1.61 * cos(t * 8 + Double(id)), .red)
            }
        }
        for side in [-1.0, 1.0] {
            let a = camera.project(SIMD3(-9, side * 0.11, 2.88))
            let b = camera.project(SIMD3(9, side * 0.11, 2.88))
            line(a, b, 16, .coal)
            line(a, b, 7, .red)
        }
        for i in -9..<9 {
            let p = SIMD3<Double>(Double(i) + wrap(distance * 2, 1), 0, 2.88)
            line(
                camera.project(p + SIMD3<Double>(0, -0.16, 0)), camera.project(p + SIMD3<Double>(0, 0.16, 0)),
                6, .red)
        }
    }

    func freeFall(_ t: Double, _ view: FallView) {
        let f = t - Interlude.freeFall
        let k = InstrumentalBeat(t)
        let swell = sin(2.78 * f)
        let breath = 0.5 + 0.5 * sin(3.19 * f)
        let coming = ease(0.1, 1.64, f)

        switch view {
        case .city:
            let camera = Orbit(
                center: pt(915 + 219 * swell, 929), yaw: 0.42 + 0.87 * swell,
                pitch: 0.68 + 0.44 * coming, radius: 273 - 92 * coming + 23 * k.kick, distance: 13.72)
            birdseye(t, camera, 4.36 * f)
            rect(0, 0, 1920, 1080, .coal.alpha(0.23))
            if f < 0.4 { rect(0, 0, 1920, 1080, .coal.alpha(1 - snap(0, 0.42, f))) }
            var p = Pose(t)
            let stroke = WingBeat(age: f + 0.109)
            let catchAir = stroke.recoil
            p.drift = 0.56 + 0.21 * coming + 0.12 * stroke.lift(0.31)
            p.air = 0.86 + 0.23 * coming + 0.18 * stroke.lift(0.295)
            p.extend(f) { age in
                0.21 + 0.52 * ease(0.1, 1.64, age) + 0.18 * stroke.lift(0.11 + f - age)
            }
            p.tilt = -0.172 + 0.291 * coming + 0.105 * catchAir
            p.glow = 0.27 + k.strike * 0.37
            p.gaze = -2.39 + 0.88 * coming
            p.blink(72.837)
            let center = pt(
                2076 - 1122 * snap(0, 1.59, f) - 239 * ease(1.37, 2, f),
                592 + 58 * swell - 36 * catchAir + 38 * coming)
            let s = 0.648 + 0.331 * coming + 0.034 * sin(f * tau * 2 - 1.31) + 0.375 * ease(1.46, 2, f)
            let pitch = -0.398 + 0.503 * coming + 0.071 * swell - 0.063 * catchAir
            streaks(t, 86, -2167, .pearl.alpha(0.54), drop: 0.51)
            illuminated(0.07, 0.11) {
                self.camera(pt(503, 362), center, s, pitch) { glide(p, FlightPose(p, stroke)) }
            }
        case .face:
            let v = f - 2
            let zoom = 1.47 + 0.58 * ease(0, 1.77, v) + 0.048 * Score.swell(t, phase: 0.43)
            var p = Pose(t)
            p.turn = -0.42 + 0.71 * ease(0.12, 1.56, v)
            p.nod = 0.77 - 1.69 * ease(0, 0.63, v)
            p.yaw = -0.531 * (1 - ease(0.14, 1.49, v))
            p.gaze = -5.21 + 7.8 * ease(0.82, 0.96, v)
            p.air = 1.16 + 0.54 * sin(3.5 * t)
            p.tension = 0.57 + 0.34 * ease(0.57, 1.05, v)
            p.blink(74.66)
            p.tilt = 0.23 * swell
            p.reach = 0.61 * breath
            p.reflection = 0.46 + k.strike * 0.31
            gradient(.wine, .red, pt(300, 680), pt(1800, 120))
            for i in 0..<16 {
                let r = Double(i) * 168 + wrap((f - 2) * 287, 336)
                ring(988, 551, r, 67, i.isMultiple(of: 2) ? .coal : .plum)
                ring(988, 551, r - 44, 5, .pearl.alpha(0.54))
            }
            scraps(v, origin: pt(334, 422), count: 27, scale: 1.17)
            illuminated(0.092, 0.16, 2697 - wrap(v * 2406, 3440)) {
                camera(pt(0, 341), pt(930 + 161 * swell, 565), zoom, 0.021) { drawPortrait(p) }
            }
            streaks(t, 64, 2753, .ivory.alpha(0.58), drop: 0.19)

        case .tracks:
            let g = f - 4
            let curve = sin(.pi * g)
            rightOfWay(
                t, 981 + g * 2752, turn: 1.42 * curve, bank: 0.051 * curve, sun: 329, sign: "NIGHT",
                scarlet: true, cabDepth: mix(1450, 242, g / 2))
            let flurry = snap(0, 1.58, g)
            for i in (0..<46).reversed() {
                let id = i * 73 + 11
                let u = frac(g * 0.33 + randomUnit(id))
                let v = (0.21 + 1.28 * pow(u, 4)) * snap(0, 0.085, u) * (1 - ease(0.95, 1, u))
                if v < 0.001 { continue }
                let p = pt(976, 520) + dir(randomUnit(id + 31) * tau + g * 0.67) * (381 + u * 1082) * flurry
                place(p, 1.18 * g + Double(i) * 3.24, v) {
                    let a = sin(g * 15 + Double(i) * 4.07)
                    moth(a, 0.37, i % 3 == 0 ? .ivory : .red)
                }
            }
        case .palm:
            let u = f - 6
            let resting = ease(0.18, 1.16, u)
            let off = ease(1.18, 1.974, u)
            gradient(.dusk, .navy, pt(960, 0), pt(960, 1080))
            moon(pt(945, 463), 352 + 32 * k.kick, .red)
            blocks(t * 612, 1274, 1.3, .coal, .lilac, seed: 933)
            streaks(t, 142, 796, .silk.alpha(0.66), drop: 0.61)
            let palm = pt(1610 - 168 * resting, 1135 - 156 * resting)
            place(palm, 0.41 - 0.16 * resting, 9.31) {
                openPalm(Palm(0.16 + 0.36 * resting), sleeve: true)
            }
            let p = pt(308 + 565 * resting, 208 + 142 * resting + 64 * cos(u * 6.22) * (1 - 0.83 * resting))
            place(p, 0.42 * swell, 1.29 + 0.12 * k.kick) {
                moth(0.57 + 0.77 * sin(22 * t) * (1 - resting), 0.22, .pearl)
            }
            if off > 0 {
                for i in 0...14 {
                    let y = Double(i) * 74
                    let w = 2210 * ease(0, 0.71 + 0.23 * randomUnit(i), off)
                    rect(i % 2 == 0 ? 0 : 1920 - w, y, w, 75, .coal)
                }
            }
        }
    }
}
