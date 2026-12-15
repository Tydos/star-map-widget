// Draws the Moon as a disk with only its lit part bright, turned so the lit edge faces the Sun.
import CoreGraphics
import Foundation

public enum MoonGlyph {
    static let darkSide = CGColor(red: 0.16, green: 0.17, blue: 0.20, alpha: 1.0)
    static let litSide = CGColor(red: 0.96, green: 0.94, blue: 0.86, alpha: 1.0)

    // `litAngle` is the direction (radians, 0 = right, counterclockwise) the bright edge faces.
    static func draw(at center: CGPoint, radius: Double, fraction: Double, litAngle: Double, in context: CGContext) {
        context.setFillColor(darkSide)
        context.fillEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))

        let terminatorStretch = 1.0 - 2.0 * fraction
        let path = CGMutablePath()
        let steps = 40
        for step in 0...steps {
            let t = -Double.pi / 2 + Double.pi * Double(step) / Double(steps)
            path.addLine(to: rotated(x: radius * cos(t), y: radius * sin(t), by: litAngle, around: center), firstPoint: step == 0)
        }
        for step in 0...steps {
            let t = Double.pi / 2 - Double.pi * Double(step) / Double(steps)
            path.addLine(to: rotated(x: terminatorStretch * radius * cos(t), y: radius * sin(t), by: litAngle, around: center), firstPoint: false)
        }
        path.closeSubpath()
        context.setFillColor(litSide)
        context.addPath(path)
        context.fillPath()
    }

    // A small square picture of a moon phase, for the list under the map.
    public static func image(phase: MoonPhase, southernHemisphere: Bool, pixelSize: Int) -> CGImage? {
        guard let context = CGContext(
            data: nil, width: pixelSize, height: pixelSize, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }
        let litOnRight = phase.isWaxing != southernHemisphere
        let size = Double(pixelSize)
        draw(at: CGPoint(x: size / 2, y: size / 2), radius: size / 2 * 0.92, fraction: phase.illuminatedFraction,
             litAngle: litOnRight ? 0 : Double.pi, in: context)
        return context.makeImage()
    }

    static func rotated(x: Double, y: Double, by angle: Double, around center: CGPoint) -> CGPoint {
        return CGPoint(x: center.x + x * cos(angle) - y * sin(angle), y: center.y + x * sin(angle) + y * cos(angle))
    }
}

private extension CGMutablePath {
    func addLine(to point: CGPoint, firstPoint: Bool) {
        if firstPoint {
            move(to: point)
        } else {
            addLine(to: point)
        }
    }
}
