import CoreGraphics

extension Canvas {
    // A lock is defined by two cubic curves and a tapered return. The
    // highlight bends along the same centreline as the lower shadow.
    func lock(
        _ start: CGPoint, _ a: CGPoint, _ b: CGPoint, _ mid: CGPoint, _ c: CGPoint, _ d: CGPoint,
        _ tip: CGPoint,
        _ width: Double, _ base: Ink, _ high: Ink, _ low: Ink, _ outline: Ink = .lead
    ) {
        let delta = c - b
        let tangent = delta * (1 / max(hypot(delta.x, delta.y), 1))
        let left = mid - tangent * min(67, hypot(mid.x - b.x, mid.y - b.y))
        let right = mid + tangent * min(71, hypot(mid.x - c.x, mid.y - c.y))

        // Perpendicular offsets travel with the stroke, from the crown to
        // the last curl, whether the lock hangs down or streams behind her.
        func normal(_ vector: CGPoint, _ scale: Double) -> CGPoint {
            pt(vector.y, -vector.x) * (width * scale / max(1, hypot(vector.x, vector.y)))
        }
        let v0 = normal(left - start, 0.39)
        let v1 = normal(delta, 0.56)
        let v2 = normal(d - mid, 0.46)
        let v3 = normal(tip - right, 0.22)

        inked(base, outline, 1.12, start) {
            self.cubicTo(a + v0, left + v1, mid + v1)
            self.cubicTo(right + v2, d + v3, tip)
            self.cubicTo(d - v3, right - v2, mid - v1)
            self.cubicTo(left - v1, a - v0, start)
        }
        shape(low, start) {
            self.cubicTo(a - v0, left - v1, mid - v1 * 0.9)
            self.cubicTo(right - v2, d - v3, tip)
            self.cubicTo(d - v3 * 0.41, right - v2 * 0.34, mid - v1 * 0.48)
            self.cubicTo(left - v1 * 0.49, a - v0 * 0.35, start)
        }
        shape(high, start) {
            self.cubicTo(a + v0 * 0.3, left, mid + v1 * 0.12)
            self.cubicTo(right + v2 * 0.35, d + v3 * 0.17, tip)
            self.cubicTo(d + v3 * 0.48, right + v2 * 0.78, mid + v1 * 0.73)
            self.cubicTo(left + v1 * 0.57, a + v0 * 0.42, start)
        }
    }

    func tresses(_ p: Pose, front: Bool) {
        let a = p.curl
        let sway = p.sway
        let f = p.air
        let h = p.drift
        let w = 42 * a + 81 * f + 188 * h
        let u = 44 * sway + 85 * f + 119 * h
        let y = -45 * f + 17 * sway - 122 * h

        if !front {
            let v = 18 * sway + 31 * f
            inked(.shadow, .lead, 1.4, 276, 149) {
                cubicTo(421, 118, 398 + v, 257, 430 + v, 309)
                cubicTo(436 + u, 429, 349 + v, 464, 446 + w * 0.64, 577 + y)
                quadTo(397 + 0.53 * w, 564 + y, 353, 491 + y)
                lineTo(312, 398)
                lineTo(255, 301)
            }
            lock(
                pt(349, 146), pt(435, 258), pt(360, 242), pt(436 + v, 329), pt(478 + u, 397),
                pt(373 + w, 513), pt(502 + w, 574 + y), 26, .periwinkle, .silk, .shadow)
            lock(
                pt(350, 172), pt(358, 351), pt(526 + v, 334), pt(455 + v, 455), pt(406 + v, 556),
                pt(565 + w, 598), pt(397 + w, 650 + y), 48, .periwinkle, .silk, .shadow)
            path(.silk, 1.6, 374, 218) { cubicTo(579 + u, 386, 324 + w, 452, 550 + w, 604 + y) }
            lock(
                pt(366, 234), pt(511 + u, 329), pt(404 + u, 426), pt(457 + u, 509), pt(482 + w, 574),
                pt(453 + w, 679), pt(366 + w, 672 + y), 25, .silk, .ice, .shadow)
            lock(
                pt(276, 162), pt(197, 237), pt(301, 317), pt(257 + v, 361), pt(222 + v, 406),
                pt(248 + v, 448), pt(249 + v, 459), 23, .shadow, .periwinkle, .dusky)
            return
        }
        let v = 0.34 * u
        lock(
            pt(308, 180), pt(339, 302), pt(420 + v, 382), pt(393 + v, 500), pt(372 + w, 601),
            pt(414 + w, 643), pt(373 + 0.5 * w, 666 + y), 44, .periwinkle, .silk, .shadow)
        lock(
            pt(311, 205), pt(289, 297), pt(464 + v, 356), pt(406 + v, 478), pt(375 + 0.68 * w, 550),
            pt(524 + w, 612), pt(468 + w, 683 + y), 30, .silk, .ice, .shadow)
        lock(
            pt(321, 171), pt(366, 313), pt(477 + v, 253), pt(421 + u, 371), pt(356 + 0.7 * w, 470),
            pt(394 + w, 605), pt(506 + w, 614 + y), 37, .silk, .ice, .periwinkle)
        lock(
            pt(334, 151), pt(374, 307), pt(489 + v, 270), pt(450 + u, 419), pt(391 + 0.7 * w, 539),
            pt(504 + w, 554), pt(445 + w, 675 + y), 16, .silk, .ice, .periwinkle)
        path(.ice, 1.75, 369, 266) { cubicTo(558 + v, 391, 357 + u, 503, 522 + w, 603 + y) }
        lock(
            pt(304, 174), pt(311, 350), pt(403 + v, 296), pt(373 + v, 426), pt(342 + u, 544),
            pt(459 + w, 488), pt(507 + w, 590 + y), 58, .silk, .ice, .periwinkle)
        lock(
            pt(350, 145), pt(331, 257), pt(439 + v, 267), pt(456 + v, 352), pt(471 + u, 416),
            pt(410 + u, 437), pt(444 + w, 498 + y), 14, .ice, .glint, .periwinkle)
        lock(
            pt(315, 166), pt(324, 304), pt(426 + v, 346), pt(371 + v, 401), pt(358 + v, 440),
            pt(319 + u, 467), pt(371 + 0.31 * u, 539 + y * 0.4), 19, .silk, .ice, .periwinkle)
        path(.ice, 2.3, 375, 373) { cubicTo(429 + u, 502, 337 + w, 522, 504 + w, 625 + y) }
    }
}
