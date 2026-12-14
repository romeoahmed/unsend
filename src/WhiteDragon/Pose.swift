import CoreGraphics

// Landmarks on the left profile. All shots, including the flight rig, use
// the same pivot for the head and the same centre for the eye.
let profileEyeCenter = pt(195, 296)
let profileNeckPivot = pt(242, 366)

struct Pose {
    let time: Double

    // Expression and head movement
    var lid = 1.0
    var gaze = 0.0
    var lookDown = 0.0
    var lip = 0.0
    var roundness = 0.0
    var spread = 0.0
    var tilt = 0.0
    var tension = 0.0
    var worry = 0.0
    var turn = 0.0
    var yaw = 0.0
    var smile = 0.0
    var nod = 0.0

    // Window light and reflections
    var glow = 0.0
    var reflection = 0.0
    var reflectedTrain: Double?

    // A view of the right cheek hides the clasp on the far temple.
    var rightProfile = false

    // Reach and follow-through
    var reach = 0.0
    var slump = 0.0
    var gesture = Gesture.rest
    var elbowLag = 0.0
    var wristLag = 0.0
    var clothLag = 0.0
    var unfolding = 0.0

    // Airflow and wing motion
    var air = 0.55
    var drift = 0.0
    var wings = 0.0
    private var wingTrail = 0.0

    init(_ time: Double) { self.time = time }

    // The membrane carries the stroke from the wrist to the outer rib.
    mutating func beatWings(_ t: Double, _ stroke: (Double) -> Double) {
        wings = stroke(t)
        wingTrail = stroke(t - 0.156) - wings
    }

    func rib(_ u: Double) -> Double { wings + u * wingTrail }
    var breath: Double { 2.8 * sin(3.4 * time) }

    // Sample a continuous cue at four phases. Delays are in seconds, so
    // every shutter tap and every out-of-order frame sees the same gesture.
    mutating func extend(_ t: Double, _ motion: (Double) -> Double) {
        reach = motion(t)
        elbowLag = motion(t - 0.078) - reach
        wristLag = motion(t - 0.141) - reach
        clothLag = motion(t - 0.244) - reach
    }

    mutating func blink(_ at: Double, _ hold: Double = 0) {
        lid *= 1 - ease(at - 0.087, at, time) + ease(at + hold + 0.017, at + hold + 0.166, time)
    }

    var curl: Double { air * (sin(3.6 * time) + 0.41 * cos(6.3 * time + 0.34)) }
    var sway: Double { air * (cos(3.6 * time - 0.26) + 0.28 * sin(5.4 * time)) }
    var swing: Double { 0.043 + 0.065 * sway + 0.057 * cos(4.7 * time) }
}

extension Pose {
    static let headOrigin = pt(126.1, 0)
    static let headScale = 0.679
    static let hip = pt(263, 537)

    // The torso hinges at the waistband, independently of the train. All
    // contact points use this same transform, including the feet of the moth.
    var lean: Double {
        -0.083 * ease(0.24, 1.15, reach) + 0.012 * curl - 0.121 * slump
    }

    func shoulderSpace(_ point: CGPoint) -> CGPoint {
        Pose.hip + (point - Pose.hip).rotated(lean) + pt(0, breath)
    }

    var shoulder: CGPoint {
        let lift = ease(0.22, 1.07, reach)
        return pt(311 - 8 * lift - 5 * slump, 314 - 10 * lift + 7 * slump)
    }

    var upperAngle: Double {
        if case .pane = gesture { return 0.05 + 0.535 * reach + 0.023 * curl }
        return 1.04 * reach + 0.025 * curl
    }

    var lowerAngle: Double {
        if case .pane = gesture { return 0.32 + 2.716 * (reach + elbowLag) }
        return -0.08 + 1.95 * (reach + elbowLag) + 0.022 * sway
    }

    var elbow: CGPoint { shoulder + dir(.pi / 2 + upperAngle) * 175 }
    var wrist: CGPoint { elbow + dir(.pi / 2 + lowerAngle) * 151 }

    var wristAngle: Double {
        if case .pane = gesture { return 0.71 + 2.301 * (reach + wristLag) }
        return 2.01 * (reach + wristLag) - 0.08 + 0.05 * sway
    }
}

extension Pose {
    var fingertip: CGPoint {
        shoulderSpace(wrist + gesture.indexFinger.tip.rotated(wristAngle - .pi / 2))
    }

    var eye: CGPoint { landmark(profileEyeCenter) }
    var lips: CGPoint { landmark(pt(176, 349 + lip * 2.6)) }

    private func landmark(_ position: CGPoint) -> CGPoint {
        let rotated = profileNeckPivot + (position - profileNeckPivot).rotated(tilt)
        return shoulderSpace(Self.headOrigin + rotated * Self.headScale)
    }

    // Angle of the cupped hand relative to the upper body, with the
    // bracelet following the forearm across the small bend at the wrist.
    var palmAngle: Double { 0.52 * (wristAngle - .pi / 2) - 0.035 }
}
