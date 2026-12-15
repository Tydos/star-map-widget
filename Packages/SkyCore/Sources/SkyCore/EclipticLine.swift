// Draws the faint dashed line the Sun, Moon, and planets travel along.
import CoreGraphics
import Foundation

enum EclipticLine {
    static let color = CGColor(red: 0.85, green: 0.70, blue: 0.35, alpha: 0.35)

    static func draw(date: Date, mapRadius: Double, context: CGContext, toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) {
        context.saveGState()
        context.setStrokeColor(color)
        context.setLineWidth(max(0.5, mapRadius / 260.0))
        context.setLineDash(phase: 0, lengths: [mapRadius / 50.0, mapRadius / 70.0])
        var previous: (point: CGPoint, altitude: Double)? = nil
        for longitude in stride(from: 0.0, through: 360.0, by: 2.0) {
            let sky = EclipticPosition(longitude: longitude, latitude: 0, distance: 1).skyCoordinate(on: date, ofDate: false)
            let current = toCanvas(sky.rightAscension, sky.declination)
            if let previous = previous, previous.altitude > -5 || current.altitude > -5 {
                context.move(to: previous.point)
                context.addLine(to: current.point)
            }
            previous = current
        }
        context.strokePath()
        context.restoreGState()
    }
}
