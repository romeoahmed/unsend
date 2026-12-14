import CoreGraphics

struct Ink: Sendable {
    let r, g, b, a: Double

    init(_ hex: Int) {
        r = Double((hex >> 16) & 255) / 255
        g = Double((hex >> 8) & 255) / 255
        b = Double(hex & 255) / 255
        a = 1
    }

    private init(_ r: Double, _ g: Double, _ b: Double, _ a: Double) {
        self.r = r
        self.g = g
        self.b = b
        self.a = a
    }

    func alpha(_ value: Double) -> Ink { Ink(r, g, b, a * sat(value)) }

    func to(_ c: Ink, _ w: Double) -> Ink {
        Ink(mix(r, c.r, w), mix(g, c.g, w), mix(b, c.b, w), mix(a, c.a, w))
    }

    // Use the same display-referred swatches for solids and gradient stops.
    // The Metal pass handles the print response and delivery primaries.
    static let space = CGColorSpace(name: CGColorSpace.sRGB)!

    func gradient(to end: Ink) -> CGGradient? {
        CGGradient(
            colorSpace: Self.space, colorComponents: [r, g, b, a, end.r, end.g, end.b, end.a],
            locations: nil, count: 2)
    }

    static let coal = Ink(0x090d19)
    static let navy = Ink(0x181b37)
    static let dusk = Ink(0x323355)
    static let lake = Ink(0x585883)
    static let sky = Ink(0x8a90b8)
    static let frost = Ink(0xc5c7df)
    static let ivory = Ink(0xf2eedf)
    static let red = Ink(0xf13539)
    static let scarlet = Ink(0xff5440)
    static let signalRed = Ink(0xd43b48)
    static let wine = Ink(0xa51a31)
    static let blue = Ink(0x4040c1)
    static let violet = Ink(0x6354ad)
    static let iris = Ink(0x9684cf)
    static let lilac = Ink(0xbeb8e4)
    static let pearl = Ink(0xe2e1f6)
}

// The dragon is inked in three values. The paper and the city have harder
// edges. Both share a common dark violet so she belongs in the windows.
extension Ink {
    static let plum = Ink(0x221e43)
    static let lead = Ink(0x423661)
    static let dusky = Ink(0x726099)
    static let shadow = Ink(0x9983b8)
    static let periwinkle = Ink(0xc6b5d7)
    static let silk = Ink(0xf5eae7)
    static let irisRim = Ink(0x6e5a90)
    static let irisLight = Ink(0xd5c2f0)
    static let ice = Ink(0xfff7ef)
    static let skin = Ink(0xffe3da)
    static let flush = Ink(0xf4c4bd)
    static let rose = Ink(0xd58f9f)
    static let orchid = Ink(0xb79ddb)
    static let petal = Ink(0xfacbd6)
    static let glint = Ink(0xfffffd)
}
