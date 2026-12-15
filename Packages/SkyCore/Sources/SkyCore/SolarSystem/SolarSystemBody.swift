// The Sun, Moon, and bright planets, and where each one is in the sky at a given time.
import Foundation

public enum SolarSystemBody: CaseIterable {
    case sun, moon, mercury, venus, mars, jupiter, saturn

    public static let planets: [SolarSystemBody] = [.mercury, .venus, .mars, .jupiter, .saturn]

    public var name: String {
        switch self {
        case .sun: return "Sun"
        case .moon: return "Moon"
        case .mercury: return "Mercury"
        case .venus: return "Venus"
        case .mars: return "Mars"
        case .jupiter: return "Jupiter"
        case .saturn: return "Saturn"
        }
    }

    // Earth-centered position. Distance is in Earth radii for the Moon and astronomical units otherwise.
    public func eclipticPosition(on date: Date) -> EclipticPosition {
        let earth = KeplerOrbit.heliocentric(.earthMoonCenter, on: date)
        switch self {
        case .moon:
            return MoonPosition.geocentric(on: date)
        case .sun:
            return EclipticPosition.fromRectangular(x: -earth.x, y: -earth.y, z: -earth.z)
        default:
            let planet = KeplerOrbit.heliocentric(orbitBody, on: date)
            return EclipticPosition.fromRectangular(x: planet.x - earth.x, y: planet.y - earth.y, z: planet.z - earth.z)
        }
    }

    public func skyCoordinate(on date: Date, ofDate: Bool = false) -> SkyCoordinate {
        return eclipticPosition(on: date).skyCoordinate(on: date, ofDate: ofDate)
    }

    var orbitBody: OrbitBody {
        switch self {
        case .mercury: return .mercury
        case .venus: return .venus
        case .mars: return .mars
        case .jupiter: return .jupiter
        default: return .saturn
        }
    }
}
