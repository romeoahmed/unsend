import CoreGraphics

// Drawing coordinates use a 1920 × 1080 frame with the origin at top left.
let tau = 2 * Double.pi

func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> CGRect {
    CGRect(x: x, y: y, width: w, height: h)
}

func mix(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func sat(_ x: Double) -> Double { min(1, max(0, x)) }
func ramp(_ a: Double, _ b: Double, _ t: Double) -> Double { sat((t - a) / (b - a)) }

func ease(_ a: Double, _ b: Double, _ t: Double) -> Double {
    let x = ramp(a, b, t)
    return x * x * (3 - 2 * x)
}

func snap(_ a: Double, _ b: Double, _ t: Double) -> Double {
    let x = 1 - ramp(a, b, t)
    return 1 - x * x * x * x
}

func frac(_ x: Double) -> Double { x - floor(x) }
func wrap(_ x: Double, _ span: Double) -> Double { frac(x / span) * span }
func dir(_ angle: Double) -> CGPoint { pt(cos(angle), sin(angle)) }

func bell(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ t: Double) -> Double {
    ease(a, b, t) * (1 - ease(c, d, t))
}

// A seed identifies a piece of paper, a star or a lit window across frames.
func randomUnit(_ seed: Int) -> Double {
    var bits = UInt32(truncatingIfNeeded: seed) &+ 0x9e37_79b9
    bits = (bits ^ (bits >> 16)) &* 0x21f0_aaad
    bits = (bits ^ (bits >> 15)) &* 0x735a_2d97
    return Double(bits ^ (bits >> 15)) / 4_294_967_296
}

extension CGPoint {
    static func + (p: CGPoint, q: CGPoint) -> CGPoint { pt(p.x + q.x, p.y + q.y) }
    static func - (p: CGPoint, q: CGPoint) -> CGPoint { pt(p.x - q.x, p.y - q.y) }
    static func * (p: CGPoint, s: Double) -> CGPoint { pt(p.x * s, p.y * s) }

    func rotated(_ angle: Double) -> CGPoint {
        pt(cos(angle) * x - sin(angle) * y, sin(angle) * x + cos(angle) * y)
    }

    func to(_ p: CGPoint, _ t: Double) -> CGPoint { self + (p - self) * t }
}

func quadratic(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ x: Double) -> CGPoint {
    a.to(b, x).to(b.to(c, x), x)
}

func cubic(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint, _ x: Double) -> CGPoint {
    quadratic(a, b, c, x).to(quadratic(b, c, d, x), x)
}

// Vanishing point in image space. Width, height and the distance along
// the carriage are expressed in the same units.
struct Lens {
    let focus: CGPoint
    let focal: Double

    func project(_ x: Double, _ y: Double, _ z: Double) -> CGPoint {
        focus + pt(x, y) * (focal / max(z, 0.001))
    }
}

// Yaw, then pitch about the target. Positive view depth approaches the camera.
struct Orbit {
    var center: CGPoint
    var radius: Double
    let distance: Double
    private let yawCos, yawSin, pitchCos, pitchSin: Double

    init(center: CGPoint, yaw: Double, pitch: Double, radius: Double, distance: Double) {
        self.center = center
        self.radius = radius
        self.distance = distance
        yawCos = cos(yaw)
        yawSin = sin(yaw)
        pitchCos = cos(pitch)
        pitchSin = sin(pitch)
    }

    func view(_ v: SIMD3<Double>) -> SIMD3<Double> {
        let u = v.x * yawCos - v.y * yawSin
        let depth = v.x * yawSin + v.y * yawCos
        return SIMD3<Double>(u, depth * pitchSin - v.z * pitchCos, depth * pitchCos + v.z * pitchSin)
    }

    func project(_ v: SIMD3<Double>) -> CGPoint {
        let a = view(v)
        return center + pt(a.x, a.y) * (radius * distance / max(0.1, distance - a.z))
    }
}
