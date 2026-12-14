import CoreGraphics

extension Canvas {
    // The front view, profile and macro shot share one iris. Draw in a
    // unit circle so reflections follow the scale of the eye.
    func drawIris(_ centre: CGPoint, _ rx: Double, _ ry: Double, _ pose: Pose) {
        place(centre, 0, rx) {
            context.scaleBy(x: 1, y: ry / rx)
            let strain = sat(pose.tension)
            let rim = Ink.lead.to(.plum, 0.61 * strain)
            let upper = Ink.irisRim.to(.violet, 0.37 * strain)
            let pool = Ink.irisLight.to(.petal, 0.28 * strain)
            disc(0, 0, 1.01, rim)
            circleMask(0, 0, 0.962) {
                gradient(upper, pool, pt(0, -0.59), pt(0, 0.78))
                for i in 0..<26 {
                    let a = tau * Double(i) / 26
                    let ray = dir(a)
                    let length = 0.69 + 0.18 * randomUnit(i)
                    line(ray * (0.4 + 0.13 * randomUnit(i + 34)), ray * length, 0.012, .ice.alpha(0.29))
                }
                let aperture = 0.21 + 0.12 * strain + 0.019 * cos(5.7 * pose.time)
                oval(0, -0.13, aperture * 1.04, 0.427, Ink.dusky.alpha(0.63))
                oval(0, -0.102, aperture * 0.63, 0.267, .plum)
                shape(.orchid.alpha(0.73), -0.74, 0.29) {
                    quadTo(-0.06, 0.879, 0.64, 0.28)
                    quadTo(0.1, 1.16, -0.74, 0.29)
                }
                shape(.ice.alpha(0.55), -0.53, 0.52) {
                    quadTo(-0.11, 0.872, 0.58, 0.52)
                    quadTo(0.1, 1.076, -0.53, 0.52)
                }
                disc(0.25, 0.49, 0.067, .glint)
                disc(0.439, 0.42, 0.058, .glint)
                disc(-0.46, -0.164, 0.107, .glint)
                disc(-0.274, -0.101, 0.037, .glint)
                if let front = pose.reflectedTrain {
                    // Move the visible left edge to zero for coach culling.
                    place(-1, 0) {
                        expose(0.39) {
                            train(front: front, top: -0.132, scale: 0.00076, cars: 2)
                        }
                    }
                } else if pose.reflection > 0 {
                    for i in -2...2 {
                        rect(Double(i) * 0.38 - 0.14, -0.33, 0.28, 0.19, .ice.alpha(pose.reflection * 0.71))
                    }
                }
            }
        }
    }
}
