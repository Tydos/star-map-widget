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

    // Puts a label to the right of a dot, or to its left if the right side would run off the round map.
    mutating func placeBeside(_ text: String, dot: CGPoint, dotRadius: Double, size: CGFloat, color: CGColor,
                              mapCenter: CGPoint, mapRadius: Double, in context: CGContext) {
        var labelPoint = CGPoint(x: dot.x + dotRadius + 3, y: dot.y - size / 3)
        let box = MapText.frame(text, at: labelPoint, size: size, centered: false)
        let farX = box.maxX - mapCenter.x
        let farY = box.midY - mapCenter.y
        if (farX * farX + farY * farY).squareRoot() > mapRadius {
            labelPoint.x = dot.x - dotRadius - 3 - box.width
        }
        _ = place(text, at: labelPoint, size: size, color: color, centered: false, in: context)
    }
}
