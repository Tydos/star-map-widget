// Measures and draws short text labels onto a Core Graphics canvas.
import CoreGraphics
import CoreText
import Foundation

enum MapText {
    // The box the text would cover, without drawing it.
    static func frame(_ text: String, at point: CGPoint, size: CGFloat, centered: Bool) -> CGRect {
        let width = CGFloat(CTLineGetTypographicBounds(makeLine(text, size: size, color: MapPalette.clear), nil, nil, nil))
        let origin = textOrigin(at: point, width: width, size: size, centered: centered)
        return CGRect(x: origin.x, y: origin.y - size * 0.25, width: width, height: size * 1.1)
    }

    static func draw(_ text: String, at point: CGPoint, size: CGFloat, color: CGColor, centered: Bool, in context: CGContext) {
        let line = makeLine(text, size: size, color: color)
        let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        context.textPosition = textOrigin(at: point, width: width, size: size, centered: centered)
        CTLineDraw(line, context)
    }

    static func makeLine(_ text: String, size: CGFloat, color: CGColor) -> CTLine {
        let font = CTFontCreateWithName("Helvetica Neue" as CFString, size, nil)
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color
        ]
        return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
    }

    static func textOrigin(at point: CGPoint, width: CGFloat, size: CGFloat, centered: Bool) -> CGPoint {
        if centered {
            return CGPoint(x: point.x - width / 2.0, y: point.y - size / 2.8)
        }
        return point
    }
}
