import CoreGraphics

// Each elevation starts with the same jewelled band. The drop hangs
// independently of the instep. The knot sits on the toe, clear of the strap.
extension Canvas {
    private func buckle(_ swing: Double, rise: Double, drop: Double = 0.41) {
        inked(.silk, .lead, 1.1, -19, -4) {
            quadTo(0, rise - 4, 19, -4)
            quadTo(20, 0, 19, 3)
            quadTo(0, rise + 3, -19, 3)
            quadTo(-20, -1, -19, -4)
        }
        path(.glint, 1.8, -16, -1.4) { quadTo(0, rise - 1.4, 16, -1.4) }
        inked(.periwinkle, .lead, 0.85, 17, -4.6) {
            lineTo(19.6, -5)
            lineTo(20, 3)
            lineTo(17, 3.6)
        }
        let pin = 0.5 * rise
        crystal(0, pin, 4.1, 5.4, .ice)
        pendant(0, pin + 5, drop, swing)
    }

    // The rear foot stands a little higher in the picture. Its longer
    // diagonal across the opening is drawn from the ankle to the shoe tip.
    func frontShoe(_ p: Pose, far: Bool) {
        let toe = far ? -28.0 : 3.8
        let skin: Ink = far ? .flush : .skin

        func foot(_ x: Double, _ y: Double) -> CGPoint {
            pt(x + toe * ease(1, 94, y), y)
        }
        inked(skin, .plum, 1.1, -17.4, -2) {
            cubicTo(foot(-15, 15), foot(-19, 16), foot(-19.5, 37))
            quadTo(foot(-21, 46), foot(-20, 70))
            quadTo(foot(0, 91), foot(20, 67))
            cubicTo(foot(20, 33), foot(16, 32), foot(17.4, -2))
        }
        shape(far ? .rose : .flush, -16, 2) {
            cubicTo(foot(-17, 41), foot(-20, 47), foot(-16, 69))
            quadTo(foot(-11, 72), foot(-6, 65))
            quadTo(foot(-16, 54), foot(-16, 2))
        }
        buckle(p.swing * 0.46, rise: 4.6, drop: 0.32)
        if !far {
            pendant(-16, 2, 0.51, 0.07 + p.swing * 0.29)
            path(.lead, 0.86, foot(-19.8, 43)) {
                quadTo(foot(-2, 36), foot(0, 42))
                quadTo(foot(5, 37), foot(20, 45))
            }
            for side in [-1.0, 1] {
                let gem = foot(side * 10, 40)
                crystal(gem.x, gem.y, 2.5, 3.1, .silk)
            }
            let stone = foot(0, 45)
            crystal(stone.x, stone.y, 3.4, 5.5)
            crystal(stone.x, stone.y + 8.3, 1.66, 3.2, .ice)
        }

        let toeBox = {
            self.quadTo(foot(-3, 83), foot(20, 65))
            self.cubicTo(foot(25, 86), foot(18, 93), foot(1.6, 105))
            self.quadTo(foot(0, 106), foot(-2, 105))
            self.cubicTo(foot(-16, 95), foot(-25, 90), foot(-20, 65))
        }
        inked(far ? .silk : .ice, .plum, 1.1, foot(-20, 65), toeBox)
        shape(.periwinkle, foot(-20, 68)) {
            quadTo(foot(-20, 90), foot(0, 104))
            quadTo(foot(-10, 92), foot(-14, 71))
        }
        path(.shadow, 0.85, foot(-20, 80)) {
            quadTo(foot(-18, 93), foot(0, 103))
            quadTo(foot(16, 92), foot(20, 82))
        }
        let knot = foot(-0.3, 74)
        clasp(knot.x, knot.y, 9.46, 0.21)
        crystal(knot.x, knot.y + 13.4, 1.96, 3.47, .silk)
    }

    func profileShoe(_ p: Pose) {
        inked(.ice, .plum, 1.42, 174, 1333) {
            quadTo(177, 1322, 207, 1308)
            cubicTo(237, 1317, 265, 1290, 290, 1214)
            quadTo(319, 1248, 305, 1278)
            quadTo(299, 1294, 301, 1335)
            lineTo(295, 1335)
            cubicTo(296, 1289, 297, 1275, 280, 1287)
            cubicTo(263, 1298, 259, 1331, 244, 1334)
            quadTo(234, 1336, 176, 1335)
        }
        shape(.periwinkle, 249, 1326) {
            cubicTo(268, 1286, 278, 1278, 306, 1267)
            quadTo(300, 1290, 299, 1329)
            quadTo(304, 1249, 249, 1326)
        }
        path(.shadow, 1.13, 175, 1332) {
            quadTo(183, 1334, 238, 1332)
            cubicTo(257, 1332, 260, 1284, 292, 1275)
            quadTo(306, 1271, 308, 1263)
        }
        shape(.silk, 293, 1224) {
            quadTo(316, 1257, 294, 1264)
            quadTo(303, 1254, 293, 1224)
        }
        rect(295, 1332, 6, 3.6, .lead)
        place(272, 1215, -0.027, 1.077) { buckle(0.35 * p.swing, rise: 1.7, drop: 0.32) }
        path(.lead, 1.2, 246, 1246) { quadTo(258, 1253, 271, 1257) }
        crystal(260, 1255, 3.7, 5.2, .ice)
        crystal(259, 1263, 1.94, 3.2)
        clasp(208, 1308, 10.6, -0.59)
        crystal(204, 1322, 2.1, 3.6)
    }

    func backShoe(_ p: Pose, _ side: Double) {
        inked(.skin, .plum, 1.32, -23, 1068) {
            quadTo(-14, 1131, -18, 1183)
            quadTo(-22, 1212, -16, 1221)
            lineTo(18, 1221)
            quadTo(15, 1210, 18, 1182)
            quadTo(14, 1123, 23, 1071)
        }
        shape(.flush, -15, 1126) {
            quadTo(5, 1162, 17, 1166)
            quadTo(3, 1159, -17, 1176)
        }

        // The foreshortened outsole sits behind the counter and the narrow heel.
        inked(.periwinkle, .plum, 1.24, -17, 1217) {
            cubicTo(-23, 1243, -15, 1256, -22, 1278)
            quadTo(-21, 1284, -16, 1285)
            quadTo(2, 1289, 19, 1285)
            cubicTo(27, 1282, 15, 1262, 18, 1218)
        }
        shape(.shadow, -17, 1222) {
            quadTo(-6, 1269, -15, 1283)
            quadTo(-2, 1281, 9, 1285)
            quadTo(17, 1245, 19, 1226)
        }
        path(.lead, 1.32, -20, 1281) { quadTo(-4, 1285, 21, 1281) }
        inked(.silk, .plum, 1.35, 0, 1184) {
            cubicTo(-28, 1202, -22, 1226, -15, 1237)
            cubicTo(-3, 1248, -4, 1263, -3, 1299)
            lineTo(3, 1299)
            cubicTo(2, 1264, 3, 1247, 15, 1237)
            cubicTo(26, 1223, 25, 1202, 0, 1184)
        }
        shape(.ice, -15, 1211) {
            quadTo(-2, 1192, 14, 1208)
            quadTo(21, 1223, 0, 1229)
            quadTo(-18, 1223, -15, 1211)
        }
        shape(.periwinkle, 12, 1197) {
            quadTo(33, 1227, 10, 1235)
            quadTo(0, 1244, 2, 1296)
            quadTo(-2, 1251, 9, 1231)
            quadTo(21, 1222, 12, 1197)
        }
        shape(.glint, -11, 1200) {
            quadTo(-23, 1212, -12, 1225)
            quadTo(-15, 1216, -11, 1200)
        }
        path(.shadow, 1.1, -17, 1233) { quadTo(0, 1220, 16, 1233) }
        rect(-3.2, 1295, 6.4, 4, .lead)
        place(0, 1182) { buckle(0.39 * p.swing * side, rise: -6.2) }
    }

    func raisedHeel(far: Bool) {
        if far {
            inked(.silk, .lead, 1.48, -12, 1) {
                quadTo(-48, 24, -34, 103)
                lineTo(-31, 103)
                quadTo(-29, 48, -11, 50)
            }
        }
        inked(.skin, .plum, 1.49, -17, -6) {
            quadTo(-13, 20, -24, 57)
            quadTo(-32, 92, -3, 111)
            quadTo(28, 91, 19, 54)
            quadTo(14, 29, 16, -4)
        }
        shape(.flush, -12, 4) {
            quadTo(-15, 55, -23, 60)
            lineTo(-6, 97)
            lineTo(-4, 0)
        }
        inked(.ice, .plum, 1.41, -24, 55) {
            quadTo(-7, 82, 20, 52)
            quadTo(27, 87, -4, 132)
            quadTo(-34, 89, -24, 55)
        }
        shape(.periwinkle, -22, 71) {
            quadTo(-9, 103, -4, 125)
            quadTo(-5, 107, 12, 69)
        }
        inked(.silk, .lead, 1.33, -18, -12) {
            quadTo(-8, -7, 17, -10)
            lineTo(17, 1)
            quadTo(0, 6, -18, -1)
        }
        for j in -2...2 { crystal(Double(j) * 8, -4 - 1.2 * Double(j * j), 4.3, 6.1, .ice) }
        line(pt(0, 0), pt(-1, 31), 1.4, .plum)
        crystal(0, 19, 5.1, 9.3, .silk)
        clasp(-3, 85, 12.3)
    }

    func streamShoe() {
        inked(.skin, .plum, 1.4, -5, -14) {
            quadTo(27, -31, 61, -8)
            quadTo(79, 12, 87, 26)
            quadTo(52, 8, 6, 15)
            lineTo(-4, 14)
        }
        shape(.flush, 0, -12) {
            quadTo(49, -17, 67, 6)
            quadTo(23, -7, 0, 2)
        }
        inked(.ice, .lead, 1.3, 6, -16) {
            quadTo(36, -38, 49, -22)
            quadTo(64, -13, 81, -13)
            lineTo(82, -9)
            quadTo(58, -10, 54, -7)
            quadTo(76, 12, 103, 35)
            quadTo(82, 31, 46, 13)
            quadTo(63, 12, 54, -6)
            quadTo(37, -20, 6, -16)
        }
        shape(.periwinkle, 13, -18) {
            quadTo(36, -31, 47, -22)
            quadTo(43, -18, 13, -18)
        }
        shape(.periwinkle, 61, 16) {
            lineTo(91, 29)
            lineTo(72, 17)
        }
        path(.plum, 1.7, 0, -17) { quadTo(9, 1, -2, 18) }
        for j in -2...2 {
            let i = Double(j)
            crystal(1 - 0.61 * i * i, i * 7, 3.5, 4.1, .silk)
        }
        crystal(-4, 20, 3.6, 5.6)
        clasp(63, 14, 8)
    }
}
