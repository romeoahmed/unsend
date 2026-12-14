extension Canvas {
    // The train settles on the floor behind the forward foot.
    func skirt(_ p: Pose) {
        let u = 51 * p.sway + 38 * p.air
        let h = 32 * p.curl + 32 * p.air
        let v = 11 * p.sway
        let d = 29 * p.drift
        let edge = pt(269 + u + 32 * p.drift, 1067 + v - 3 * d)

        inked(.periwinkle, .lead, 1.38, -59, 419) {
            lineTo(66, 430)
            lineTo(92, 603)
            lineTo(186 + h, 1014)
            lineTo(edge)
            cubicTo(155 + u, 1118, 103, 1057, 34, 1081)
            cubicTo(-18, 1103, -59, 1046, -114, 1078)
            quadTo(-168 + u, 1112, -260 + u - 32 * p.drift, 1072 - 2 * d)
            quadTo(-161 + h, 950, -119, 669)
        }
        shape(.shadow, -73, 524) {
            quadTo(-19, 633, 19 + h, 937)
            quadTo(24 + h, 1013, 71 + 0.5 * u, 1073)
            quadTo(11, 1064, -28, 1080)
            cubicTo(-60, 1050, -23 + h, 970, -73, 524)
        }
        shape(.silk, -70, 776) {
            cubicTo(-77, 892, -37 + h, 1008, -100, 1070)
            quadTo(-84, 1064, -69, 1065)
            quadTo(-36 + h, 993, -70, 776)
        }
        for s in [-1.0, 1] {
            scope {
                if s < 0 { mirror() }
                let x = 275 + s * u
                let f = 42 * p.drift + s * h
                let top = 1071 - 2 * d + s * v
                inked(.silk, .lead, 1.29, 82, 478) {
                    quadTo(97, 608, 137 + f, 796)
                    quadTo(175 + f, top - 38, x - 53, top - 44)
                    quadTo(x - 34, top - 40, x - 24, top - 22)
                    quadTo(x + 14, top - 28, x + 10, top - 9)
                    quadTo(x + 40, top - 7, x + 19, top + 10)
                    quadTo(x + 14, top + 35, x - 22, top + 33)
                    quadTo(x - 36, top + 54, x - 75, top + 35)
                    quadTo(x - 108, top + 51, x - 134, top + 36)
                    quadTo(80 + f, 1087, 92 + f, 1040)
                    lineTo(58 + f, 881)
                }
                shape(.periwinkle, 118, 762) {
                    quadTo(162 + f, 1006, x - 11, top - 19)
                    quadTo(x - 27, top - 13, x + 10, top - 8)
                    quadTo(x - 16, top - 7, x - 64, top + 7)
                    quadTo(209 + f, top - 21, 177 + f, top + 37)
                }
                shape(.ice, 112, 632) {
                    quadTo(153 + f, 986, x - 74, top - 34)
                    lineTo(x - 43, top)
                    lineTo(x - 68, top - 6)
                    lineTo(x - 98, top + 24)
                    quadTo(154 + f, 950, 112, 632)
                }
                path(.shadow, 1.27, x - 80, top - 71) { quadTo(x - 53, top + 4, x + 13, top - 9) }
                path(.ice, 2.4, x - 35, top - 3) { quadTo(x - 6, top + 24, x + 28, top) }
                path(.lead, 1.35, x - 54, top + 37) { quadTo(x - 51, top + 16, x - 21, top + 9) }
                path(.shadow, 1.48, x - 113, top + 37) { quadTo(x - 90, top + 25, x - 88, top - 5) }
            }
        }

        inked(.flush, .plum, 1.14, 24, 922) {
            quadTo(38, 968, 25.8, 1010)
            lineTo(58.2, 1010)
            quadTo(66, 965, 64, 923)
        }
        place(42, 1010, 0, 0.933) { frontShoe(p, far: true) }
        let leg = {
            self.cubicTo(-92, 624, -51, 701, -65, 777)
            self.cubicTo(-75, 830, -67, 863, -60, 901)
            self.cubicTo(-52, 952, -54, 984, -53.4, 1022)
            self.lineTo(-18.6, 1022)
            self.cubicTo(-17, 973, -28, 951, -14, 890)
            self.cubicTo(-6, 834, -2, 799, -12, 764)
            self.quadTo(-21, 735, -14, 536)
        }
        inked(.skin, .plum, 1.37, -93, 536, leg)
        stencil(-93, 536, leg) {
            shape(.flush, -76, 621) {
                quadTo(-34, 645, -49, 716)
                quadTo(-49, 757, -38, 777)
                quadTo(-55, 751, -66, 797)
                quadTo(-49, 723, -76, 621)
            }
            shape(.flush, -56, 790) {
                cubicTo(-71, 876, -42, 933, -45, 992)
                quadTo(-46, 1042, -35, 1073)
                lineTo(-66, 1083)
                lineTo(-83, 823)
            }
            shape(.ice, -25, 776) {
                quadTo(-7, 843, -36, 951)
                quadTo(-22, 827, -25, 776)
            }
        }
        path(.rose, 0.8, -50, 750) { quadTo(-45, 743, -37, 749) }
        path(.lead, 1.43, -81, 656) { quadTo(-58, 666, -35, 656) }
        for j in -2...2 {
            let k = Double(j)
            crystal(-58 + 10.12 * k, 660.7 - 1.1 * k * k, 4.6, 5.8, .silk)
        }
        crystal(-57, 671, 4.1, 7.6)
        path(.lead, 1.14, -73, 658) {
            quadTo(-72, 690, -51, 696)
            lineTo(-44, 670)
        }
        path(.ice, 1.07, -74, 660) { quadTo(-67, 692, -55, 693) }
        for i in -3...3 {
            let f = Double(i)
            disc(-57 + 4 * f, 689 - 0.81 * f * f, 2.4, .dusky)
            disc(-58 + 4 * f, 689 - 0.81 * f * f, 1.5, .ice)
        }
        crystal(-55, 698, 5, 9)
        place(-36, 1022) { frontShoe(p, far: false) }

        // The short velvet return behind the slit remains on the hip when
        // the sleeve flies out. Only the lining shows through its folds.
        let side = 0.37 * u - 24 * p.drift
        inked(.silk, .lead, 1.37, -39, 426) {
            quadTo(-67, 426, -84, 477)
            quadTo(-103, 594, -113 + side, 779)
            cubicTo(-126 + side, 876, -128 + side, 1016, -180 + side, 1063)
            quadTo(-143 + side, 1092, -105 + side, 1062)
            cubicTo(-90 + side, 965, -118 + side, 863, -96 + side, 769)
            quadTo(-78 + side, 704, -82 + side, 651)
            quadTo(-62 + side, 615, -51, 621)
            lineTo(-33, 593)
        }
        shape(.periwinkle, -76, 493) {
            cubicTo(-77, 592, -132 + side, 925, -128 + side, 975)
            quadTo(-112 + side, 987, -113 + side, 1064)
            lineTo(-102 + side, 730)
            lineTo(-80 + side, 649)
        }
        shape(.ice, -69, 498) {
            lineTo(-82 + side, 626)
            lineTo(-55, 596)
        }
        path(.shadow, 1.24, -85, 540) { quadTo(-78 + side, 584, -86 + side, 643) }
        let shift = 15 * p.air + 18 * p.curl
        let y = 1084 - 2 * d
        let x = 159 + u
        let panel = {
            self.quadTo(54, 458, 76, 495)
            self.cubicTo(99, 689, 70 + h, 915, 176 + u, y - 55)
            self.quadTo(202 + u, y - 15, 244 + u, y - 13)
            self.quadTo(271 + u, y + 2, 241 + u, y + 14)
            self.quadTo(236 + u, y + 48, 185 + u, y + 29)
            self.quadTo(171 + u, y + 56, x - 19, y + 38)
            self.quadTo(x - 70, y + 51, 61 + u, y + 24)
            self.cubicTo(80 + u, y - 15, -6 + shift, 1040 - d, -4 + shift, 992 - d)
            self.quadTo(-6 + shift, 936 - d, -23 + shift, 929 - d)
            self.cubicTo(-19 + shift, 907, -12 + shift, 871, -12 + shift, 842)
            self.quadTo(-12 + shift, 801, -27 + shift, 764)
            self.quadTo(-41 + shift, 752, -29 + shift, 722)
            self.quadTo(-21 + shift, 702, -53 + shift, 685)
            self.quadTo(-62 + shift, 680, -51 + shift, 645)
            self.quadTo(-46 + shift, 631, -73 + shift, 608)
            self.quadTo(-78 + shift, 577, -70, 482)
        }
        inked(.silk, .lead, 1.37, -35, 422, panel)
        stencil(-35, 422, panel) {
            gradient(.ice, .pearl, pt(21, 644), pt(52 + h, 1047))
            shape(.silk, -67, 503) {
                quadTo(31, 652, 68, 507)
                quadTo(5, 720, -67, 503)
            }
            shape(.periwinkle, -65, 501) {
                quadTo(17, 616, 66, 507)
                quadTo(4, 631, -65, 501)
            }
            shape(.periwinkle, -76, 499) {
                lineTo(-2 + h, 824)
                lineTo(-25 + shift, 886)
                lineTo(-93, 630)
            }
            shape(.silk, -36, 566) {
                quadTo(55 + h, 976, 110 + u, y + 32)
                lineTo(17 + shift, 952)
            }
            shape(.ice, -61, 524) {
                lineTo(-18 + shift, 780)
                lineTo(-44 + shift, 745)
            }
            shape(.ice, -12, 624) {
                quadTo(69 + h, 901, 135 + u, y + 37)
                lineTo(32 + shift, 887)
            }
            shape(.periwinkle, 53, 499) {
                quadTo(27 + h, 849, 139 + u, y + 1)
                quadTo(52 + h, 822, 75, 537)
            }
            shape(.shadow, 71, 539) {
                quadTo(95 + h, 941, 217 + u, y - 21)
                lineTo(136 + u, y - 123)
            }
            shape(.ice, 23, 587) {
                quadTo(74 + h, 1025, 225 + u, y + 22)
                lineTo(182 + u, y - 1)
            }
            path(.shadow, 1.2, -8 + shift, 982 - d) {
                cubicTo(53 + shift, y + 17, 88 + u, y + 26, 175 + u, y + 12)
                quadTo(213 + u, y - 3, 266 + u, y + 2)
            }
            path(.ice, 3, -8 + shift, 978 - d) { cubicTo(53 + shift, y + 13, 88 + u, y + 22, 175 + u, y + 8) }
            for i in 0..<4 {
                let a = Double(i)
                let xx = x - 101 + 47 * a
                shape(.periwinkle, xx - 29, y - 47 + 10 * a) {
                    quadTo(xx + 1, y + 29, xx + 27, y + 22)
                    quadTo(xx + 2, y + 32, xx - 1, y + 61)
                }
                path(.shadow, 1.32, xx - 8, y + 54) { quadTo(xx + 1, y + 13, xx + 13, y + 13) }
            }

            for (a, b, r) in [(9 + shift, 954 - d, 17.0), (39 + shift, 1009 - d, 16), (112 + u, y - 14, 19)] {
                embroideredRose(a, b, r)
            }
        }
    }

    func embroideredRose(_ x: Double, _ y: Double, _ r: Double) {
        crystal(x, y - r - 9, 0.37 * r, 0.54 * r, .silk)
        clasp(x, y, r, 0.28)
        for k in [-1.0, 1.0] {
            path(.shadow, 1, x, y + r + 2) {
                quadTo(x + 0.92 * k * r, y + 1.34 * r, x + k * r * 1.51, y + 0.51 * r)
            }
            for i in 0..<4 {
                let t = Double(i) / 4
                let a = x + (0.54 + t) * k * r
                let b = y + (1.21 - 0.64 * t) * r
                oval(a, b, 1.37, 2.39, .periwinkle)
            }
        }
    }
}
