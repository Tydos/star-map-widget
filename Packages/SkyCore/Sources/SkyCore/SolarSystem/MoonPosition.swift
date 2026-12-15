// Works out where the Moon is, using Paul Schlyter's method (stjarnhimlen.se/comp/ppcomp.html).
import Foundation

enum MoonPosition {
    // Earth-centered position along the year-2000 path of the Sun; distance is in Earth radii.
    static func geocentric(on date: Date) -> EclipticPosition {
        let d = AstroTime.julianDay(for: date) - 2451543.5

        let node = 125.1228 - 0.0529538083 * d
        let inclination = 5.1454
        let perigee = 318.0634 + 0.1643573223 * d
        let a = 60.2666
        let e = 0.054900
        let meanAnomaly = AstroTime.normalizedDegrees(115.3654 + 13.0649929509 * d)

        let E = SkyProjection.radians(KeplerOrbit.solveKepler(meanAnomaly: meanAnomaly, eccentricity: e))
        let xv = a * (cos(E) - e)
        let yv = a * (1 - e * e).squareRoot() * sin(E)
        let trueAnomaly = atan2(yv, xv)
        let r = (xv * xv + yv * yv).squareRoot()

        let n = SkyProjection.radians(node)
        let i = SkyProjection.radians(inclination)
        let angle = trueAnomaly + SkyProjection.radians(perigee)
        let x = r * (cos(n) * cos(angle) - sin(n) * sin(angle) * cos(i))
        let y = r * (sin(n) * cos(angle) + cos(n) * sin(angle) * cos(i))
        let z = r * sin(angle) * sin(i)
        let plain = EclipticPosition.fromRectangular(x: x, y: y, z: z)

        let corrections = perturbations(d: d, node: node, perigee: perigee, moonAnomaly: meanAnomaly)
        let precessionTo2000 = -3.82394e-5 * d
        return EclipticPosition(
            longitude: AstroTime.normalizedDegrees(plain.longitude + corrections.longitude + precessionTo2000),
            latitude: plain.latitude + corrections.latitude,
            distance: plain.distance + corrections.distance
        )
    }

    // The largest pulls of the Sun on the Moon's orbit, in degrees and Earth radii.
    static func perturbations(d: Double, node: Double, perigee: Double, moonAnomaly: Double) -> (longitude: Double, latitude: Double, distance: Double) {
        let sunAnomaly = 356.0470 + 0.9856002585 * d
        let sunPerihelion = 282.9404 + 4.70935e-5 * d
        let sunLongitude = sunAnomaly + sunPerihelion
        let moonLongitude = moonAnomaly + perigee + node
        let elongation = moonLongitude - sunLongitude
        let argumentOfLatitude = moonLongitude - node

        func s(_ degrees: Double) -> Double { return sin(SkyProjection.radians(degrees)) }
        func c(_ degrees: Double) -> Double { return cos(SkyProjection.radians(degrees)) }
        let Mm = moonAnomaly, Ms = sunAnomaly, D = elongation, F = argumentOfLatitude

        var longitude = -1.274 * s(Mm - 2 * D)
        longitude += 0.658 * s(2 * D)
        longitude += -0.186 * s(Ms)
        longitude += -0.059 * s(2 * Mm - 2 * D)
        longitude += -0.057 * s(Mm - 2 * D + Ms)
        longitude += 0.053 * s(Mm + 2 * D)
        longitude += 0.046 * s(2 * D - Ms)
        longitude += 0.041 * s(Mm - Ms)
        longitude += -0.035 * s(D)
        longitude += -0.031 * s(Mm + Ms)
        longitude += -0.015 * s(2 * F - 2 * D)
        longitude += 0.011 * s(Mm - 4 * D)

        var latitude = -0.173 * s(F - 2 * D)
        latitude += -0.055 * s(Mm - F - 2 * D)
        latitude += -0.046 * s(Mm + F - 2 * D)
        latitude += 0.033 * s(F + 2 * D)
        latitude += 0.017 * s(2 * Mm + F)

        let distance = -0.58 * c(Mm - 2 * D) - 0.46 * c(2 * D)
        return (longitude, latitude, distance)
    }
}
