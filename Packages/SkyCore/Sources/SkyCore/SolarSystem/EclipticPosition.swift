// A position measured along the Sun's yearly path, and its conversion to the star map's sky grid.
import Foundation

public struct EclipticPosition {
    public let longitude: Double
    public let latitude: Double
    public let distance: Double

    // Sky grid position in the star catalog's frame (year 2000), or in today's frame when `ofDate` is true.
    // Rise and set times use today's frame; drawing among the stars uses the year 2000 frame.
    public func skyCoordinate(on date: Date, ofDate: Bool) -> SkyCoordinate {
        let daysSince2000 = AstroTime.julianDay(for: date) - 2451543.5
        var longitude = self.longitude
        var tilt = 23.4393
        if ofDate {
            longitude += 3.82394e-5 * daysSince2000
            tilt -= 3.563e-7 * daysSince2000
        }

        let lon = SkyProjection.radians(longitude)
        let lat = SkyProjection.radians(latitude)
        let eps = SkyProjection.radians(tilt)

        let x = cos(lat) * cos(lon)
        let y = cos(lat) * sin(lon)
        let z = sin(lat)
        let yEquator = y * cos(eps) - z * sin(eps)
        let zEquator = y * sin(eps) + z * cos(eps)

        let rightAscension = AstroTime.normalizedDegrees(SkyProjection.degrees(atan2(yEquator, x)))
        let declination = SkyProjection.degrees(atan2(zEquator, (x * x + yEquator * yEquator).squareRoot()))
        return SkyCoordinate(rightAscension: rightAscension, declination: declination)
    }

    // Builds a position from x, y, z coordinates along the Sun's path.
    static func fromRectangular(x: Double, y: Double, z: Double) -> EclipticPosition {
        let distance = (x * x + y * y + z * z).squareRoot()
        let longitude = AstroTime.normalizedDegrees(SkyProjection.degrees(atan2(y, x)))
        let latitude = SkyProjection.degrees(atan2(z, (x * x + y * y).squareRoot()))
        return EclipticPosition(longitude: longitude, latitude: latitude, distance: distance)
    }
}
