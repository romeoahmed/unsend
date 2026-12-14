import CoreGraphics

extension Canvas {
    func moonSea(_ t: Double) {
        let f = t - Echo.sea
        let sound = EchoBeat(t)
        let unveil = ease(-0.107, 2.265, f)
        let open = ease(0.42, 3.57, f)
        let draw = ease(1.663, 4.286, f)
        let lake = 622.0 + 24 * sin(f * 1.13)
        let pole = pt(968 + 139 * open, 439 - 112 * open)
        let r = 356 + 65 * (1 - open) + 3 * sound.bloom
        let distance = 106 * f

        gradient(.coal, .lake, pt(929, 42), pt(933, 683))
        firmament(t, pole, 0.069 * f, 0.018, 0.91)
        let whites = Ink.ivory.to(.petal, 0.38)
        moon(pole, r, whites, shadow: .iris.alpha(0.47))
        ring(pole, r + 5 + 28 * (1 - sound.bloom), 2, .pearl.alpha(0.36 * sound.bloom))
        place(-312, 0) {
            blocks(distance * 0.57, 683, 0.51, .dusk, .lilac, seed: 621, span: 2871)
            blocks(distance * 0.81, 751, 0.63, .navy, .red, seed: 55, span: 2753)
        }
        let position = 2427 - 1091 * f

        func bridge(_ mirror: Bool) {
            for i in -1...10 {
                let x = Double(i) * 237 - wrap(distance, 237)
                rect(x - 7, lake - 58, 15, 61, .coal)
                polygon([pt(x - 57, lake - 59), pt(x + 57, lake - 59), pt(x, lake - 18)], .coal)
            }
            rect(-211, lake - 67, 2536, 12, .coal)
            rect(-211, lake - 65, 2536, 2, .red)
            train(front: position, top: lake - 144, scale: 0.158, cars: 9, dark: mirror)
        }
        bridge(false)
        mask(box(-1, lake, 1923, 1082 - lake)) {
            gradient(.dusk, .coal, pt(932, lake), pt(947, 1010))
            for i in 0..<76 {
                let z = Double(i) / 76
                let y = lake + z * 462
                let depth = 2.91 * z + 0.08 * f
                let u = sin(depth * 6.04 + t * 2.6) + cos(depth * 127 + 0.51 * f)
                let width = (279 + 138 * cos(z * 2.7)) * max(0.16, 1 + 0.33 * u)
                let c = Ink.iris.to(.pearl, 0.84 * randomUnit(i + 55))

                rect(pole.x - width * 0.49 + 78 * u, y, width, 2 + 4 * randomUnit(i), c.alpha(0.51 * (1 - z)))
            }
            scope {
                context.translateBy(x: 0, y: lake * 1.84)
                context.scaleBy(x: 1, y: -0.84)
                context.setAlpha(0.23)
                bridge(true)
            }
            ripples(f, lake, pole.x, 462, 0.69)
        }

        // She follows the train with her head, lets her right wrist float
        // towards it, then folds her wings. The moon takes the sharp attacks.
        let turn = bell(0.23, 1.48, 1.76, 3.25, f)
        let gust = bell(1.515, 2.601, 2.78, 4.367, f)

        func wings(_ delay: Double) -> Double {
            let u = f - delay
            let first = bell(0.014, 0.711, 0.737, 1.391, u)
            let second = bell(1.354, 2.602, 2.71, 3.83, u)
            return -0.416 + 0.832 * first + 1.332 * second + 0.287 * ease(3.41, 4.24, u)
        }
        var p = Pose(t)
        p.extend(f) { u in
            0.091 + 0.163 * bell(0.119, 0.956, 1.037, 1.56, u)
                + 0.569 * bell(1.456, 2.729, 2.841, 4.144, u)
        }
        p.unfolding = gust
        p.air = 0.319 + 0.597 * open + 0.32 * gust + 0.179 * turn
        p.turn = 0.117 + 0.849 * turn - 0.543 * bell(1.91, 3.3, 3.434, 4.23, f)
        p.tilt = -0.057 + 0.15 * turn + 0.081 * gust - 0.023 * ease(2.975, 3.934, f)
        p.nod = 0.68 - 1.037 * turn - 0.61 * gust + 0.197 * cos(3.3 * f)
        p.drift = 0.065 + 0.273 * bell(1.28, 2.678, 2.901, 4.383, f)
        let z = 0.504 + 1.431 * (1 - unveil) - 0.034 * draw
        let base = pt(947 - 469 * draw, 827 + (1 - unveil) * 1699 + 9 * sin(f * 2.92))
        let hem = pt(0, 1314)
        expose(1 - ease(1041, 1184, base.y)) {
            let view = base + pt(0, 2)

            // The silhouette and its reflection sample the same pose.
            scope {
                context.beginTransparencyLayer(auxiliaryInfo: nil)
                place(view) {
                    context.scaleBy(x: 1, y: -0.77)
                    camera(hem, .zero, z) { solid(.iris.alpha(0.32)) { backView(p, wings: wings) } }
                }
                context.setBlendMode(.destinationOut)
                for i in 0..<32 {
                    let y = Double(i) * 8.73
                    let phase = Double(i) * 39.2 + 3.2 * t
                    let x = view.x + sin(phase) * 106
                    rect(
                        x - 197, view.y + y + 3 * sin(phase), 389, 2.2 + 1.8 * cos(phase + 1.32),
                        .coal.alpha(0.78))
                }
                context.endTransparencyLayer()
            }

            for k in -1...1 {
                for at in [0.149, 0.619, 0.872] {
                    ripple(view, f - Double(k) * 2 - at, 0.81, .lilac.alpha(0.51))
                }
            }
            ripple(view + pt(135, 3), f - 2.493, 0.63, .pearl.alpha(0.31))
        }
        illuminated(0.119 + 0.051 * (1 - open), 0.079, 2136 - 997 * f) {
            camera(hem, base, z) { backView(p, wings: wings) }
        }
        ripples(f + 21.1, base.y, pole.x, 299, 0.31 + 0.121 * sound.low)
        for j in 0...2 {
            let seed = Double(j)
            let x = 2042 - 173 * f + 162 * seed
            let y = 859 - 141 * sin(0.76 * seed)
            let size = 0.37 + 0.077 * seed
            let bob = 5 * sin(f * 3 + seed)
            let roll = 0.06 * cos(f * 4 + seed)
            let fold = 0.51 + 0.12 * cos(3.41 * f + seed)

            place(x, y + 21) {
                context.scaleBy(x: 1, y: -0.63)
                place(0, bob, roll, size) { boat(.dusk, fold) }
            }
            place(x, y + bob, roll, size) { boat(j == 0 ? .red : .ivory, fold) }
        }

        let curtain = 562 * (1 - ease(0, 0.34, f))
        rect(0, 0, 1920, curtain, .coal)
        rect(0, 1080 - curtain, 1920, curtain, .coal)
    }
}
