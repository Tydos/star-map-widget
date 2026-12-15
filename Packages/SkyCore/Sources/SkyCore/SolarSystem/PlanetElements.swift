// Orbit sizes and angles for each planet, from JPL "Approximate Positions of the Planets", Table 1 (1800-2050).
import Foundation

enum OrbitBody {
    case mercury, venus, earthMoonCenter, mars, jupiter, saturn
}

// Each value is "value at year 2000" plus "change per century".
struct PlanetElements {
    let semiMajorAxis: (Double, Double)
    let eccentricity: (Double, Double)
    let inclination: (Double, Double)
    let meanLongitude: (Double, Double)
    let perihelionLongitude: (Double, Double)
    let nodeLongitude: (Double, Double)

    static func of(_ body: OrbitBody) -> PlanetElements {
        switch body {
        case .mercury:
            return PlanetElements(
                semiMajorAxis: (0.38709927, 0.00000037), eccentricity: (0.20563593, 0.00001906),
                inclination: (7.00497902, -0.00594749), meanLongitude: (252.25032350, 149472.67411175),
                perihelionLongitude: (77.45779628, 0.16047689), nodeLongitude: (48.33076593, -0.12534081))
        case .venus:
            return PlanetElements(
                semiMajorAxis: (0.72333566, 0.00000390), eccentricity: (0.00677672, -0.00004107),
                inclination: (3.39467605, -0.00078890), meanLongitude: (181.97909950, 58517.81538729),
                perihelionLongitude: (131.60246718, 0.00268329), nodeLongitude: (76.67984255, -0.27769418))
        case .earthMoonCenter:
            return PlanetElements(
                semiMajorAxis: (1.00000261, 0.00000562), eccentricity: (0.01671123, -0.00004392),
                inclination: (-0.00001531, -0.01294668), meanLongitude: (100.46457166, 35999.37244981),
                perihelionLongitude: (102.93768193, 0.32327364), nodeLongitude: (0.0, 0.0))
        case .mars:
            return PlanetElements(
                semiMajorAxis: (1.52371034, 0.00001847), eccentricity: (0.09339410, 0.00007882),
                inclination: (1.84969142, -0.00813131), meanLongitude: (-4.55343205, 19140.30268499),
                perihelionLongitude: (-23.94362959, 0.44441088), nodeLongitude: (49.55953891, -0.29257343))
        case .jupiter:
            return PlanetElements(
                semiMajorAxis: (5.20288700, -0.00011607), eccentricity: (0.04838624, -0.00013253),
                inclination: (1.30439695, -0.00183714), meanLongitude: (34.39644051, 3034.74612775),
                perihelionLongitude: (14.72847983, 0.21252668), nodeLongitude: (100.47390909, 0.20469106))
        case .saturn:
            return PlanetElements(
                semiMajorAxis: (9.53667594, -0.00125060), eccentricity: (0.05386179, -0.00050991),
                inclination: (2.48599187, 0.00193609), meanLongitude: (49.95424423, 1222.49362201),
                perihelionLongitude: (92.59887831, -0.41897216), nodeLongitude: (113.66242448, -0.28867794))
        }
    }
}
