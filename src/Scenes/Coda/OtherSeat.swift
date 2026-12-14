import CoreGraphics

extension Canvas {
    private func strap(_ x: Double, _ y: Double, _ length: Double, _ a: Double) {
        place(x, y, a) {
            rect(-14, -13, 28, length, .coal)
            rect(-8, -13, 16, length, .lake)
            rect(-6, -14, 3, length, .sky)
            rounded(box(-19, length - 48, 38, 65), 7, .navy)
            rect(-14, length - 35, 27, 45, .lake)
            bolt(pt(0, length - 27), 6, .lilac, a * 11)
            for (width, ink) in [(21.0, Ink.coal), (13.0, Ink.sky), (5.0, Ink.frost)] {
                path(ink, width, -11, length - 1) {
                    quadTo(0, length - 11, 11, length - 1)
                    lineTo(49, length + 64)
                    quadTo(58, length + 86, 33, length + 86)
                    lineTo(-33, length + 86)
                    quadTo(-58, length + 86, -49, length + 64)
                    lineTo(-11, length - 1)
                }
            }
        }
    }

    private func lastCar(_ t: Double) {
        let f = t - Coda.seat
        let sweep = 943 * f
        rect(-485, -433, 2902, 2220, .navy)
        let window = box(82, -227, 1756, 714)
        rounded(window.insetBy(dx: -39, dy: -39), 87, .sky)
        rounded(window.insetBy(dx: -32, dy: -32), 84, .lake)
        rounded(window.insetBy(dx: -26, dy: -26), 82, .coal)
        roundMask(window, 61) {
            let pole = pt(477 - 14 * f, 191 + 13 * f)
            gradient(.navy, .lake, pt(981, -60), pt(989, 490))
            firmament(t, pole, 0.03, 0.001, 0.39)
            moon(pole, 116, .wine, shadow: .navy.alpha(0.41))
            blocks(0.14 * sweep, 516, 0.49, .dusk, .iris, seed: 388)
            blocks(0.34 * sweep, 581, 0.62, .navy, .red, seed: 411)
            powerLines(0.63 * sweep, 178, 0.47, .coal, 2471)
            rect(0, 409, 1920, 90, .coal)
            for i in 0..<14 {
                let x = 204 * Double(i) - wrap(sweep, 204)
                rect(x, 429, 189, 114, .navy)
                rect(x, 429, 189, 5, .dusk)
                rect(x + 5, 440, 164, 6, .dusk)
            }
            glass(window, 253 * f)
            condensation(f, 0.43)
            for x in [691.0, 1229] {
                rect(x - 19, -253, 38, 901, .coal)
                rect(x - 15, -254, 30, 862, .dusk)
                rect(x - 15, -243, 5, 955, .lake)
            }
        }
        rect(-510, 531, 3189, 10, .coal)
        rect(-494, 544, 3301, 3, .sky)
        rect(-472, 573, 3188, 312, .coal)
        let slope = 0.154
        for j in -1...7 {
            let x = 148 + Double(j) * 325
            let dx = (x - 960) * slope
            let back = box(x - 161, 557, 322, 236)
            rounded(back, 32, .dusk)
            roundMask(back, 31) {
                gradient(.lake, .navy, pt(x, 578), pt(x, 788))
                hatch(back, 11.0, 1.13, .frost.alpha(0.116), -0.22)
                for i in -5...5 {
                    let q = x + Double(i) * 27
                    rect(q, 558, 2, 221, .navy.alpha(0.4))
                    rect(q + 2, 558, 2, 221, .sky.alpha(0.21))
                    line(pt(q, 560), pt(q, 590), 2, .sky)
                }
                rect(x - 164, 595, 334, 25, .coal.alpha(0.56))
                rect(x - 164, 597, 334, 6, .wine)
                rect(x - 167, 619, 344, 2, .sky)
            }

            let seat = [pt(x - 161, 792), pt(x + 161, 792), pt(x + 184 + dx, 978), pt(x - 184 + dx, 978)]
            cut(seat) {
                gradient(.navy, .lake, pt(x, 777), pt(x, 982))
                let r = box(x - 391, 780, 802, 214)
                hatch(r, 19, 2, .sky.alpha(0.24), dx / 222)
                for i in 0...11 {
                    rect(x - 417, 797 + 15.8 * Double(i), 819, 1.7, .coal.alpha(0.16))
                }
            }
            rounded(box(x + dx - 186, 944, 373, 74), 18, .dusk)
            rounded(box(x + dx - 184, 940, 368, 29), 12, .lake)
            rect(x + dx - 167, 945, 334, 3, .sky)
            rect(x + dx - 167, 996, 334, 4, .navy)
        }
        for s in [-1.0, 1] {
            let x = 960 + 923 * s
            rect(x - 70, -240, 155, 868, .dusk)
            rect(x - 57, -218, 2, 839, .sky)
            for (d, w, c) in [(0.0, 34.0, Ink.coal), (0, 24, .lake), (-6, 5, .pearl)] {
                line(pt(x + d, -181), pt(x + d, 1203), w, c)
                path(c, w, x + d, 524) {
                    quadTo(x + d, 603, x + d - s * 65, 603)
                    lineTo(x + d - s * 65, 1104)
                }
            }
            rect(x - 27, 133, 55, 57, .navy)
            rect(x - 27, 812, 55, 127, .navy)
        }

        for j in 0...5 {
            let k = Double(j)
            let a = 0.079 * sin(2.81 * f + 0.31 * k) + 0.017 * cos(4.17 * f + k)
            strap(196 + k * 304, -44, 174 + 3 * cos(k * 1.92), a)
        }
    }

    func otherSeat(_ t: Double) {
        let f = t - Coda.seat
        let drift = ease(0.09, 4.174, f)
        let panDown = ease(0, 3.79, f)
        let pushIn = ease(2.493, 4.106, f)
        let open = ease(2.115, 3.093, f)
        let extract = ease(3.089, 4.842, f)
        let tear = ease(4.861, 5.831, f)
        let fold = ease(5.518, 6.603, f)
        let flight = ease(6.358, 7.781, f)
        let envelope = pt(977 + 4 * cos(f * 2.21), 846 + 2 * cos(3.17 * f))
        let center =
            pt(1376, 447).to(pt(1176, 783), panDown).to(pt(983, 832), pushIn) - pt(-55, 117) * extract
        let roll = 0.026 * cos(t * 1.7) - 0.079 * drift
        let zoom = 1.064 + 0.108 * panDown + 1.842 * pushIn + 0.18 * extract
        let target = pt(961, 544 + 18 * sin(1.33 * f))
        let tilt = -0.111 + 0.169 * extract + 0.024 * sin(t * 2.21)
        let scale = 0.503 + 0.059 * open
        let ticketScale = 0.392
        let ticketOffset = pt(-6 - 46 * tear, -12 - 798 * extract + 9 * cos(1.37 * f) * extract)

        // Follow the perforation through both camera transforms so the
        // detached stub starts exactly where it lay on the ticket.
        let offset = (envelope - center) * zoom
        let onScreen = target + dir(roll) * offset.x + dir(roll + .pi / 2) * offset.y
        let yaw = roll + tilt
        let stubCenter = ticketOffset + pt(497 + 253 * tear - 129 * fold, -121 * tear + 179 * fold)
        let stub = stubCenter * (zoom * scale * ticketScale)
        let joint = onScreen + dir(yaw) * stub.x + dir(yaw + .pi / 2) * stub.y

        camera(center, target, zoom, roll) {
            lastCar(t)
            place(envelope, tilt, scale) {
                let rise = ease(0.67, 2.32, f)

                // Follow the lower edge as the paper rises off the upholstery.
                // The pool of shade broadens and disperses in the window light.
                let lift = ease(1.24, 3.20, f)
                if lift < 1, let shade = Ink.coal.alpha(0.64 * (1 - lift)).gradient(to: .coal.alpha(0)) {
                    place(0, 81 + 78 * rise) {
                        context.scaleBy(x: 334 + 66 * lift, y: 24 + 36 * lift)
                        context.drawRadialGradient(
                            shade, startCenter: .zero, startRadius: 0.32, endCenter: .zero, endRadius: 1,
                            options: .drawsBeforeStartLocation)
                    }
                }
                context.scaleBy(x: 1, y: 0.47 + 0.53 * rise)
                letter(open, .red, seal: .rosette) {
                    let mid = ticketOffset * ticketScale
                    place(mid, 0, ticketScale) {
                        mask(box(-743, -397, tear > 0 ? 1108 : 1480, 851)) {
                            ticket(punch: 3, shadow: 1 - ease(0.28, 0.98, extract))
                        }
                    }
                }
            }
        }

        // Tear along the perforation. The stub keeps the printed
        // word until the last fold closes and exposes the underside.
        let side = ticketScale * zoom * scale
        if tear > 0 && fold < 1 {
            let rot = yaw + 0.188 * tear + 1.383 * ease(0, 0.71, fold)
            place(joint, rot, side) {
                let crease = ease(0.14, 0.73, fold)
                let end = 1 - ease(0.51, 0.98, fold)
                guard end > 0.003 else { return }
                let top = 307 - 83 * crease
                let edge = 137 - 54 * crease
                let a = pt(-edge, -top)
                let b = pt(edge, -top)
                let c = pt(edge, top)
                let d = pt(-edge, top)
                let blades = [a, pt(0, -top + 61 * crease), b, c, pt(0, top - 61 * crease), d]
                context.scaleBy(x: end, y: 1 - 0.33 * crease)
                mask(box(-132, -307, 302, 614)) {
                    cut(blades) { place(-497, 0) { ticket(punch: 3, shadow: 0) } }
                }
                if crease > 0 {
                    for sign in [-1.0, 1.0] {
                        let x = pt(-131, 311 * sign)
                        let y = pt(-131 + 171 * crease, 307 * sign)
                        let apex = pt(-127, sign * (309 - 213 * crease))
                        polygon([x, apex, y], .scarlet)
                        polygon([y, apex, pt(33, sign * (307 - 145 * crease))], .red)
                    }
                }
            }
        }
        let shaft = wrap(331 * f + 317, 3283) - 752
        girder(shaft - 1712, 1551, -463, .coal.alpha(0.185))
        girder(shaft, 270, -463, .pearl.alpha(0.096))
        girder(shaft + 284, 38, -463, .glint.alpha(0.19))
        rect(0, 0, 1920, 1080, .navy.alpha(0.13 - 0.071 * extract))
        if fold > 0.28 {
            let fly = cubic(joint, pt(1594, 71), pt(551, 161), pt(275, 344), flight)
            let launch = ease(7.49, 8.06, f)
            let leading = fly.to(Canvas.mothHandoff, launch)
            let z = 1.03 - 0.12 * flight - 0.083 * launch
            let flap = mix(0.21, 0.54 + 0.79 * sin(14.27 * f), ease(0.12, 0.72, flight))
            let y = leading.y + 38 * flight * sin(6.71 * f) * (1 - launch)
            let a = 0.11 - 0.71 * sin(flight * Double.pi) + 0.26 * launch

            // The corners turn out from the stub and become the two leading edges.
            let spread = ease(0.28, 0.83, fold)
            let printed = ease(0.54, 0.963, fold)
            place(leading.x, y, a, z) {
                if printed < 1 {
                    for sign in [-1.0, 1.0] {
                        let root = pt(sign * 5, -31 * spread)
                        let tip = pt(sign * 181, -112) * spread
                        let hem = pt(sign * 80, 151) * spread
                        let crease = pt(sign * 94, 2) * spread
                        let alpha = spread * (1 - printed)

                        polygon([root, tip, crease, hem, pt(0, 29)], .red.alpha(alpha))
                        polygon([root, tip, pt(sign * 72, -59) * spread], .scarlet.alpha(alpha))
                        polygon([root, crease, hem], .wine.alpha(0.68 * alpha))
                        line(root, tip, 2, .ivory.alpha(alpha))
                    }
                }
                expose(printed) {
                    moth(flap + 0.82 * (1 - printed), 0.21 * cos(3.7 * f) * printed, .red)
                }
            }
        }
        if f < 1.43 { lastEchoes(t, pt(417 + 34 * f, 352 - 12 * f)) }
    }
}
