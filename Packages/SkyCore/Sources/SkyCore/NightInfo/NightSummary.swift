// The facts shown in the list under the map: sun and moon times, planets, and the next few nights.
import Foundation

public struct PlanetSighting: Equatable {
    public enum Status: Equatable {
        case upNow(direction: String, altitude: Int)
        case rises(at: Date)
    }

    public let name: String
    public let status: Status
}

public struct NightForecast {
    public let day: Date
    public let sunset: Date?
    public let moon: MoonPhase
}

public struct NightSummary {
    public let sunset: Date?
    public let darkStarts: Date?
    public let darkEnds: Date?
    public let sunrise: Date?
    public let moon: MoonPhase
    // Moon rise and set between sunset and sunrise only.
    public let moonrise: Date?
    public let moonset: Date?
    public let moonUpAtNightStart: Bool
    public let planets: [PlanetSighting]
    public let nextFullMoon: Date?
    public let nextNewMoon: Date?
    public let comingNights: [NightForecast]
    public let southernHemisphere: Bool
}
