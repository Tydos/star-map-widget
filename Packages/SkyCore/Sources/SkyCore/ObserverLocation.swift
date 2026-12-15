// The place on Earth the sky is drawn for, with a guess from the Mac's time zone as a backup.
import Foundation

public struct ObserverLocation: Equatable {
    public let latitude: Double
    public let longitude: Double
    public let placeName: String

    public init(latitude: Double, longitude: Double, placeName: String) {
        self.latitude = latitude
        self.longitude = longitude
        self.placeName = placeName
    }

    // Best guess from the system time zone, used when location access is not available.
    public static func fromTimeZone(_ timeZone: TimeZone = .current) -> ObserverLocation {
        if let known = TimeZoneLocations.table[timeZone.identifier] {
            return ObserverLocation(latitude: known.latitude, longitude: known.longitude, placeName: known.name)
        }
        let hoursFromGreenwich = Double(timeZone.secondsFromGMT()) / 3600.0
        let cityPart = timeZone.identifier.split(separator: "/").last ?? "Unknown"
        let readableName = cityPart.replacingOccurrences(of: "_", with: " ")
        return ObserverLocation(latitude: 40.0, longitude: hoursFromGreenwich * 15.0, placeName: readableName)
    }
}
