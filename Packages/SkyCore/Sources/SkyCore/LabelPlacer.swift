// Remembers where labels went so a new label is skipped if it would overlap one already drawn.
import CoreGraphics

struct LabelPlacer {
    private var taken: [CGRect] = []

    // Draws the label and returns true, or returns false if the spot is already used.
    mutating func place(_ text: String, at point: CGPoint, size: CGFloat, color: CGColor, centered: Bool, in context: CGContext) -> Bool {
        let box = MapText.frame(text, at: point, size: size, centered: centered).insetBy(dx: -2, dy: -1)
        for other in taken where other.intersects(box) {
            return false
        }
        taken.append(box)
        MapText.draw(text, at: point, size: size, color: color, centered: centered, in: context)
        return true
    }

    // Marks an area as used without drawing text there, such as the Moon's disk.
    mutating func reserve(_ area: CGRect) {
        taken.append(area)
    }

    // Puts a label next to a dot: right, left, above, or below, whichever is first free and inside the map.
    mutating func placeBeside(_ text: String, dot: CGPoint, dotRadius: Double, size: CGFloat, color: CGColor,
                              mapCenter: CGPoint, mapRadius: Double, in context: CGContext) {
        let width = MapText.frame(text, at: .zero, size: size, centered: false).width
        let gap = dotRadius + 3
        let candidates = [
            CGPoint(x: dot.x + gap, y: dot.y - size / 3),
            CGPoint(x: dot.x - gap - width, y: dot.y - size / 3),
            CGPoint(x: dot.x - width / 2, y: dot.y + gap),
            CGPoint(x: dot.x - width / 2, y: dot.y - gap - size)
        ]
        for point in candidates {
            let box = MapText.frame(text, at: point, size: size, centered: false)
            if isInside(box, center: mapCenter, radius: mapRadius) && isFree(box.insetBy(dx: -2, dy: -1)) {
                _ = place(text, at: point, size: size, color: color, centered: false, in: context)
                return
            }
        }
    }

    func isFree(_ box: CGRect) -> Bool {
        for other in taken where other.intersects(box) {
            return false
        }
        return true
    }

    // True when all four corners of the box sit inside the round map.
    func isInside(_ box: CGRect, center: CGPoint, radius: Double) -> Bool {
        let corners = [CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.maxX, y: box.minY),
                       CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.maxX, y: box.maxY)]
        for corner in corners {
            let dx = corner.x - center.x
            let dy = corner.y - center.y
            if (dx * dx + dy * dy).squareRoot() > radius {
                return false
            }
        }
        return true
    }
}
