// Draws everything behind the stars: the dark ground ring, the sky with a glow near the horizon, and a faint grid.
import CoreGraphics
import Foundation

enum SkyBackdrop {
    static func drawGround(context: CGContext, center: CGPoint, skyRadius: Double, outerRadius: Double) {
        let colors = [MapPalette.groundEdge, MapPalette.ground] as CFArray
        guard let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0.0, 1.0]) else {
            return
        }
        context.saveGState()
        context.addEllipse(in: circle(center: center, radius: outerRadius))
        context.clip()
        context.drawRadialGradient(gradient, startCenter: center, startRadius: skyRadius, endCenter: center, endRadius: outerRadius, options: [])
        context.restoreGState()
    }

    static func drawSky(context: CGContext, center: CGPoint, radius: Double) {
        let colors = [MapPalette.skyCenter, MapPalette.skyMiddle, MapPalette.horizonGlow] as CFArray
        guard let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0.0, 0.7, 1.0]) else {
            return
        }
        context.saveGState()
        context.addEllipse(in: circle(center: center, radius: radius))
        context.clip()
        context.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        context.restoreGState()
    }

    // Rings every 30 degrees of height and spokes every 45 degrees of direction.
    static func drawGrid(context: CGContext, center: CGPoint, radius: Double) {
        context.saveGState()
        context.setStrokeColor(MapPalette.grid)
        context.setLineWidth(max(0.5, radius / 300.0))
        context.setLineDash(phase: 0, lengths: [radius / 80.0, radius / 60.0])
        for altitude in [30.0, 60.0] {
            let point = SkyProjection.mapPoint(for: HorizonPosition(altitude: altitude, azimuth: 0))
            context.addEllipse(in: circle(center: center, radius: point.y * radius))
        }
        for step in 0..<8 {
            let edge = SkyProjection.mapPoint(for: HorizonPosition(altitude: 0, azimuth: Double(step) * 45.0))
            context.move(to: center)
            context.addLine(to: CGPoint(x: center.x + edge.x * radius, y: center.y + edge.y * radius))
        }
        context.strokePath()
        context.restoreGState()
    }

    static func drawHorizonLine(context: CGContext, center: CGPoint, radius: Double) {
        context.setStrokeColor(MapPalette.horizonLine)
        context.setLineWidth(max(1.0, radius / 160.0))
        context.strokeEllipse(in: circle(center: center, radius: radius))
    }

    static func circle(center: CGPoint, radius: Double) -> CGRect {
        return CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }
}
