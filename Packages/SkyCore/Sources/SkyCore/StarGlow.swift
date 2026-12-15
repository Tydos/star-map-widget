// Draws one star as a bright core with a soft halo around it.
import CoreGraphics

enum StarGlow {
    static func draw(at point: CGPoint, coreRadius: Double, color: CGColor, magnitude: Double, in context: CGContext) {
        if magnitude < 2.5 {
            let haloRadius = coreRadius * 3.5
            let haloColor = color.copy(alpha: 0.35) ?? color
            let colors = [haloColor, MapPalette.clear] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0.0, 1.0]) {
                context.drawRadialGradient(gradient, startCenter: point, startRadius: 0, endCenter: point, endRadius: haloRadius, options: [])
            }
        }
        context.setFillColor(color)
        context.fillEllipse(in: CGRect(x: point.x - coreRadius, y: point.y - coreRadius, width: coreRadius * 2, height: coreRadius * 2))
    }
}
