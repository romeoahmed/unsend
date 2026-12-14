import CoreGraphics

extension Canvas {
    // Look out through the windscreen. Each lit apartment on the circular
    // horizon belongs to one spectral band from the song.
    private func spinningCity(_ t: Double, _ pole: CGPoint, _ radius: Double, _ turn: Double, _ front: Bool) {
        let bands = sound.spectrum(t)
        let n = bands.count
        let k = tau / Double(n)
        let width = radius * tan(k * 0.42)
        let base: Ink = front ? .coal : .dusk
        let bulb: Ink = front ? .red : .lilac
        let a = front ? -0.411 * turn : turn

        for j in 0..<n {
            let theta = Double(j) * k + a
            let id = j * 31 + (front ? 873 : 101)
            let tall = 35 + 187 * randomUnit(id + 1)
            let h = tall + 123 * bands[j] * bands[j]
            let d = dir(theta)
            let point = pole + d * radius

            if point.x < -418 || point.x > 2338 || point.y < -418 || point.y > 1498 { continue }
            place(point, theta - .pi / 2) {
                rect(-width, -h, 2 * width, 550, base)
                rect(-0.82 * width, -h - 11, 0.86 * width, 19, base)
                if randomUnit(id + 2) > 0.58 {
                    rect(-11, -h - 63, 4.2, 65, base)
                    rect(-27, -h - 37, 37, 3.3, base)
                    disc(-9, -h - 63, 4, bulb)
                }
                let floors = Int(tall / 23)
                for i in 0..<floors {
                    let y = Double(i) * 21 - h + 11
                    let s = randomUnit(id + 44 + i)
                    let c: Ink = s > 0.78 ? bulb : base.to(.lake, 0.59)
                    if j % 4 == 0 {
                        rect(-0.82 * width, y, 1.64 * width, 6, c)
                    } else {
                        for m in -1...1 where randomUnit(id + i * 3 + m) < 0.59 {
                            rect(Double(m) * width * 0.59 - width * 0.16, y, width * 0.32, 10, c)
                        }
                    }
                }
            }
        }
        ring(pole, radius + 235, 487, base)
        ring(pole, radius + 7, 4.2, bulb)
        ring(pole, radius + 18, 2.3, bulb)
    }

    func eclipse(_ t: Double) {
        let f = t - Refrain.eclipse[0]
        let cues = Refrain.eclipse
        let note = VocalChop(t, cues)
        let strike = Score.pulse(t, fall: 9.61)
        let swell = Score.swell(t)
        let open = ease(0.53, 2.36, f)
        let flight = ease(2.54, 3.79, f)
        let push = ease(3.19, 3.94, f)
        let rise = ease(0.29, 1.84, f)
        let spin = 0.164 * f + 0.74 * rise + 0.41 * flight
        let p0 = pt(960, 540)
        let pole = pt(963 + 23 * sin(f * 3.08), 532 + 37 * cos(f * 2.34))
        let altitude = 964 - 207 * open + 54 * swell

        gradient(.dusk, .coal, pt(123, 161), pt(1747, 834))
        firmament(f, pole, spin, 0.047 + 0.11 * flight)
        spinningCity(t, pole, altitude, spin, false)
        spinningCity(t, pole, altitude + 147, spin, true)
        let sun = pole - pt(0, 146 * rise + 74 * flight)
        let radius = 427 + 27 * strike + 62 * (1 - open) - 43 * flight
        moon(sun, radius, .red, shadow: .wine)
        for j in 0..<4 {
            let h = Double(j)
            let d = wrap(0.5 * f + 0.25 * h, 1)
            ring(sun, radius + 188 * d, 3.5 - 1.85 * d, .ivory.alpha(0.81 * (1 - d)))
        }
        let close = 1 - open
        var p = Pose(t)
        p.turn = -0.29 + 0.39 * open + 0.32 * sin(3.3 * f)
        p.yaw = -0.117 - 0.441 * rise + 0.112 * cos(3.4 * f)
        p.lid = ease(0.53, 0.94, f) * (1 - 0.14 * swell)
        p.blink(169.15)
        p.tilt = 0.073 + 0.052 * sin(f * 5.82) - 0.291 * open
        p.nod = 0.83 - 1.15 * rise + 0.24 * cos(3.2 * f)
        p.gaze = -1.8 + 1.85 * rise
        p.smile = 0.21 * rise + 0.18 * open
        p.sing(0.79)
        p.air = 0.39 + 0.37 * open + 0.41 * flight
        p.extend(f) {
            0.062 + 0.63 * ease(0.53, 2.36, $0) + 0.193 * ease(2.54, 3.79, $0)
                + 0.064 * sin(4.43 * $0)
        }
        p.wings = -0.16 + 0.57 * open + 0.41 * sin(3.23 * f + 1.56) + 0.047 * swell
        p.drift = 0.04 + 0.25 * open
        p.glow = 0.32 + 0.43 * strike
        p.reflection = 0.72 + 0.25 * note.hat
        p.unfolding = ease(0.94, 2.11, f)
        let gather = 1 - ease(0.871, 1.941, f)
        let size = 0.824 + 1.073 * close + 0.37 * (1 - rise) + 0.021 * swell + 0.79 * push
        let aim = pt(0, 276 + 323 * pow(open, 1.9) - 248 * push)
        let float = p.unfolding * (23 - 16 * cos(4.1 * f))
        let target = pt(pole.x + p.unfolding * 28 * sin(2.71 * f), 535 + 23 * sin(3.21 * f) - float)
        let angle = 0.11 * close - 0.059 * open + 0.28 * push + 0.058 * sin(2.03 * f)
        let fold = ease(3.37, 3.71, f)
        let beat = bell(0.881, 1.4, 3.44, 3.695, f)
        let heart = pt(8 + 8 * sin(2.83 * f), 327 + 30 * open + 9 * cos(3.52 * f))
        illuminated(0.071 + 0.031 * close, 0.138 + 0.093 * close, 2978 - wrap(f * 1043, 3881)) {
            camera(aim, target, size, angle) {
                frontView(p, gather: gather) {
                    if beat > 0 {
                        let pulse = 0.061 + 0.209 * open + 0.106 * flight + 0.029 * swell
                        place(heart, 0.181 * sin(f * 2.73), beat * pulse) {
                            let crease = 0.37 + 0.34 * cos(6.28 * f) + 0.91 * fold
                            place(9, 20 + 6 * swell, 0, 1.045) {
                                foldedHeart(crease, shadow: true)
                            }
                            foldedHeart(crease)
                        }
                    }
                }
            }
        }

        let duration = 1.37
        for (i, at) in cues.enumerated() {
            let u = t - at
            if u < 0 || u > duration { continue }
            let sign = i % 2 == 0 ? -1.0 : 1
            let age = u / duration
            let x = sign * (656 + 54 * age + 32 * sin(3.7 * u))
            let y = mix(872, 64, age) - 91 * snap(0, 0.37, u)
            let offset = 0.105 * sin(2.71 * f) - sign * 0.119
            let z = 0.88 + 0.14 * cos(3.7 * u) + 0.084 * Score.hit(t, at)
            let hit = snap(0, 0.17, u)

            place(x + 960, y, offset, z) {
                let w = 358.0
                let h = 154.0
                let r = box(-w / 2, -h / 2, w, h)
                let shade = 1 - ease(0.45, 1.36, u)
                contour("YOU", .headline, r, .coal.alpha(shade), 12)
                contour("YOU", .headline, r, .ivory.alpha(shade), 3)
                mask(r.insetBy(dx: -4, dy: -4)) {
                    title(
                        "YOU", .headline, r.offsetBy(dx: 0, dy: h * (1 - hit)),
                        u < 0.49 ? .ivory : .red.alpha(shade))
                }
                star(pt(-sign * 219, 36 - 142 * hit), 27 * shade, .glint, 4 * u)
            }
        }
        for i in 0...36 {
            let id = i * 79
            let u = frac(randomUnit(id + 7) + 0.41 * f)
            let a = randomUnit(id) * tau + 0.51 * spin
            let r = mix(138, 1411, u)
            let pos = pole + dir(a) * r
            let k = sin(u * Double.pi) * open
            let s = (8 + 25 * randomUnit(id + 8)) * k

            if s < 0.05 { continue }
            if i % 3 == 0 {
                star(pos, s, .glint, 2.18 * f + a)
            } else {
                place(pos, a + 5 * u) {
                    let c: Ink = i % 2 == 0 ? .red : .ivory
                    polygon([pt(-s, 0), pt(s, -0.45 * s), pt(s * 1.23, 0), pt(-s * 0.73, 0.4 * s)], c)
                }
            }
        }

        let launch = ease(3.59, 3.995, f)
        if fold > 0 {
            let offset = (heart - aim) * size
            let center = target + dir(angle) * offset.x + dir(angle + .pi / 2) * offset.y
            let position = center.to(pt(960, 527), launch)
            let pitch = 1.31 * (1 - fold) + 0.73 * sin(launch * tau)
            let scale = 0.64 * size * snap(3.396, 3.626, f) + 4.508 * launch

            place(position, -0.24 * (1 - launch), scale) {
                moth(pitch, 0.09 * (1 - launch), .red)
            }
        }

        let arrival = 1 - ease(0.002, 0.39, f)
        if arrival > 0 {
            let landing = p0.to(pt(989, 663), snap(0.05, 0.38, f))
            disc(landing, 1221 * arrival, .red)
            star(landing, 878 * arrival, .ivory, 1.94 * f)
        }
    }
}
