// Puts the Moon and the bright planets on the star map, with their names.
import CoreGraphics
import Foundation

enum SolarSystemLayer {
    static func planetColor(_ body: SolarSystemBody) -> CGColor {
        switch body {
        case .mercury: return CGColor(red: 0.80, green: 0.78, blue: 0.75, alpha: 1)
        case .venus: return CGColor(red: 1.00, green: 0.97, blue: 0.85, alpha: 1)
        case .mars: return CGColor(red: 1.00, green: 0.45, blue: 0.30, alpha: 1)
        case .jupiter: return CGColor(red: 1.00, green: 0.90, blue: 0.70, alpha: 1)
        default: return CGColor(red: 0.95, green: 0.82, blue: 0.50, alpha: 1)
        }
    }

    static let labelColor = CGColor(red: 1.00, green: 0.82, blue: 0.45, alpha: 0.95)

    static func draw(date: Date, center: CGPoint, mapRadius: Double, labels: inout LabelPlacer, context: CGContext,
                     toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) {
        let labelSize = CGFloat(mapRadius < 250 ? mapRadius / 9.0 : mapRadius / 16.0)
        let radius = max(1.6, mapRadius / 75.0)

        // Dots first, each marked as taken, so no label can cover a planet.
        var shownPlanets: [(name: String, point: CGPoint)] = []
        for planet in SolarSystemBody.planets {
            let sky = planet.skyCoordinate(on: date)
            let spot = toCanvas(sky.rightAscension, sky.declination)
            if spot.altitude < 0 {
                continue
            }
            StarGlow.draw(at: spot.point, coreRadius: radius, color: planetColor(planet), magnitude: -2, in: context)
            labels.reserve(CGRect(x: spot.point.x - radius, y: spot.point.y - radius, width: radius * 2, height: radius * 2))
            shownPlanets.append((planet.name, spot.point))
        }

        drawMoon(date: date, center: center, mapRadius: mapRadius, labelSize: labelSize, labels: &labels, context: context, toCanvas: toCanvas)

        for shown in shownPlanets {
            labels.placeBeside(shown.name, dot: shown.point, dotRadius: radius, size: labelSize, color: labelColor,
                               mapCenter: center, mapRadius: mapRadius, in: context)
        }
    }

    static func drawMoon(date: Date, center: CGPoint, mapRadius: Double, labelSize: CGFloat, labels: inout LabelPlacer, context: CGContext,
                         toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) {
        let moon = SolarSystemBody.moon.eclipticPosition(on: date)
        let moonSky = moon.skyCoordinate(on: date, ofDate: false)
        let spot = toCanvas(moonSky.rightAscension, moonSky.declination)
        if spot.altitude < -1 {
            return
        }

        let phase = MoonPhase.at(date)
        let towardSun = phase.isWaxing ? -1.0 : 1.0
        let nearby = EclipticPosition(longitude: moon.longitude + towardSun, latitude: moon.latitude, distance: moon.distance)
            .skyCoordinate(on: date, ofDate: false)
        let nearbySpot = toCanvas(nearby.rightAscension, nearby.declination)
        let litAngle = atan2(nearbySpot.point.y - spot.point.y, nearbySpot.point.x - spot.point.x)

        let radius = max(3.5, mapRadius / 24.0)
        let glow = CGColor(red: 0.95, green: 0.93, blue: 0.85, alpha: 0.25)
        StarGlow.draw(at: spot.point, coreRadius: radius * 0.9, color: glow, magnitude: -10, in: context)
        MoonGlyph.draw(at: spot.point, radius: radius, fraction: phase.illuminatedFraction, litAngle: litAngle, in: context)
        labels.reserve(CGRect(x: spot.point.x - radius, y: spot.point.y - radius, width: radius * 2, height: radius * 2))

        labels.placeBeside("Moon", dot: spot.point, dotRadius: radius, size: labelSize, color: labelColor,
                           mapCenter: center, mapRadius: mapRadius, in: context)
    }
}
