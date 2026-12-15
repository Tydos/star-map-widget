// Converts a star's sky position into height above the horizon and a point on the round map.
import Foundation

public struct HorizonPosition: Equatable {
    public let altitude: Double
    public let azimuth: Double
}

public struct MapPoint: Equatable {
    public let x: Double
    public let y: Double
}

public enum SkyProjection {
    // Altitude (degrees above horizon) and azimuth (degrees from north toward east).
    public static func horizonPosition(
        rightAscension: Double,
        declination: Double,
        localSiderealTime: Double,
        latitude: Double
    ) -> HorizonPosition {
        let hourAngle = radians(localSiderealTime - rightAscension)
        let dec = radians(declination)
        let lat = radians(latitude)

        let sinAltitude = sin(dec) * sin(lat) + cos(dec) * cos(lat) * cos(hourAngle)
        let altitude = asin(max(-1.0, min(1.0, sinAltitude)))

        let eastPart = -cos(dec) * sin(hourAngle)
        let northPart = sin(dec) * cos(lat) - cos(dec) * sin(lat) * cos(hourAngle)
        let azimuth = atan2(eastPart, northPart)

        return HorizonPosition(
            altitude: degrees(altitude),
            azimuth: AstroTime.normalizedDegrees(degrees(azimuth))
        )
    }

    // Point on a map of the sky seen looking up: overhead is the center, horizon is radius 1,
    // north is up and east is on the left.
    public static func mapPoint(for position: HorizonPosition) -> MapPoint {
        let distanceFromOverhead = radians(90.0 - position.altitude)
        let radius = tan(distanceFromOverhead / 2.0)
        let azimuth = radians(position.azimuth)
        let x = -radius * sin(azimuth)
        let y = radius * cos(azimuth)
        return MapPoint(x: x, y: y)
    }

    static func radians(_ degrees: Double) -> Double {
        return degrees * Double.pi / 180.0
    }

    static func degrees(_ radians: Double) -> Double {
        return radians * 180.0 / Double.pi
    }
}
