// Finds where a body is along its oval orbit around the Sun at a given time (JPL's method).
import Foundation

enum KeplerOrbit {
    // Sun-centered x, y, z in astronomical units, along the year-2000 path of the Sun.
    static func heliocentric(_ body: OrbitBody, on date: Date) -> (x: Double, y: Double, z: Double) {
        let elements = PlanetElements.of(body)
        let centuries = (AstroTime.julianDay(for: date) - 2451545.0) / 36525.0

        let a = elements.semiMajorAxis.0 + elements.semiMajorAxis.1 * centuries
        let e = elements.eccentricity.0 + elements.eccentricity.1 * centuries
        let inclination = elements.inclination.0 + elements.inclination.1 * centuries
        let meanLongitude = elements.meanLongitude.0 + elements.meanLongitude.1 * centuries
        let perihelion = elements.perihelionLongitude.0 + elements.perihelionLongitude.1 * centuries
        let node = elements.nodeLongitude.0 + elements.nodeLongitude.1 * centuries

        let argumentOfPerihelion = perihelion - node
        let meanAnomaly = AstroTime.normalizedDegrees(meanLongitude - perihelion)
        let eccentricAnomaly = solveKepler(meanAnomaly: meanAnomaly, eccentricity: e)

        let E = SkyProjection.radians(eccentricAnomaly)
        let xOrbit = a * (cos(E) - e)
        let yOrbit = a * (1 - e * e).squareRoot() * sin(E)

        let w = SkyProjection.radians(argumentOfPerihelion)
        let n = SkyProjection.radians(node)
        let i = SkyProjection.radians(inclination)
        let x = (cos(w) * cos(n) - sin(w) * sin(n) * cos(i)) * xOrbit + (-sin(w) * cos(n) - cos(w) * sin(n) * cos(i)) * yOrbit
        let y = (cos(w) * sin(n) + sin(w) * cos(n) * cos(i)) * xOrbit + (-sin(w) * sin(n) + cos(w) * cos(n) * cos(i)) * yOrbit
        let z = (sin(w) * sin(i)) * xOrbit + (cos(w) * sin(i)) * yOrbit
        return (x, y, z)
    }

    // Solves Kepler's equation M = E - e sin E, all angles in degrees.
    static func solveKepler(meanAnomaly: Double, eccentricity: Double) -> Double {
        let eDegrees = SkyProjection.degrees(eccentricity)
        var E = meanAnomaly + eDegrees * sin(SkyProjection.radians(meanAnomaly))
        for _ in 0..<20 {
            let deltaM = meanAnomaly - (E - eDegrees * sin(SkyProjection.radians(E)))
            let deltaE = deltaM / (1 - eccentricity * cos(SkyProjection.radians(E)))
            E += deltaE
            if abs(deltaE) < 1e-7 {
                break
            }
        }
        return E
    }
}
