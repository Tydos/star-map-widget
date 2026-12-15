// Rough map positions for common time zones, used when real location is not available.
import Foundation

struct TimeZonePlace {
    let latitude: Double
    let longitude: Double
    let name: String
}

enum TimeZoneLocations {
    static let table: [String: TimeZonePlace] = [
        "America/New_York": TimeZonePlace(latitude: 40.71, longitude: -74.01, name: "New York"),
        "America/Chicago": TimeZonePlace(latitude: 41.88, longitude: -87.63, name: "Chicago"),
        "America/Denver": TimeZonePlace(latitude: 39.74, longitude: -104.99, name: "Denver"),
        "America/Phoenix": TimeZonePlace(latitude: 33.45, longitude: -112.07, name: "Phoenix"),
        "America/Los_Angeles": TimeZonePlace(latitude: 34.05, longitude: -118.24, name: "Los Angeles"),
        "America/Anchorage": TimeZonePlace(latitude: 61.22, longitude: -149.90, name: "Anchorage"),
        "Pacific/Honolulu": TimeZonePlace(latitude: 21.31, longitude: -157.86, name: "Honolulu"),
        "America/Toronto": TimeZonePlace(latitude: 43.65, longitude: -79.38, name: "Toronto"),
        "America/Vancouver": TimeZonePlace(latitude: 49.28, longitude: -123.12, name: "Vancouver"),
        "America/Mexico_City": TimeZonePlace(latitude: 19.43, longitude: -99.13, name: "Mexico City"),
        "America/Sao_Paulo": TimeZonePlace(latitude: -23.55, longitude: -46.63, name: "Sao Paulo"),
        "Europe/London": TimeZonePlace(latitude: 51.51, longitude: -0.13, name: "London"),
        "Europe/Paris": TimeZonePlace(latitude: 48.86, longitude: 2.35, name: "Paris"),
        "Europe/Berlin": TimeZonePlace(latitude: 52.52, longitude: 13.40, name: "Berlin"),
        "Europe/Madrid": TimeZonePlace(latitude: 40.42, longitude: -3.70, name: "Madrid"),
        "Europe/Rome": TimeZonePlace(latitude: 41.90, longitude: 12.50, name: "Rome"),
        "Europe/Moscow": TimeZonePlace(latitude: 55.76, longitude: 37.62, name: "Moscow"),
        "Africa/Cairo": TimeZonePlace(latitude: 30.04, longitude: 31.24, name: "Cairo"),
        "Africa/Johannesburg": TimeZonePlace(latitude: -26.20, longitude: 28.05, name: "Johannesburg"),
        "Asia/Dubai": TimeZonePlace(latitude: 25.20, longitude: 55.27, name: "Dubai"),
        "Asia/Kolkata": TimeZonePlace(latitude: 18.52, longitude: 73.86, name: "India"),
        "Asia/Calcutta": TimeZonePlace(latitude: 18.52, longitude: 73.86, name: "India"),
        "Asia/Singapore": TimeZonePlace(latitude: 1.35, longitude: 103.82, name: "Singapore"),
        "Asia/Shanghai": TimeZonePlace(latitude: 31.23, longitude: 121.47, name: "Shanghai"),
        "Asia/Tokyo": TimeZonePlace(latitude: 35.68, longitude: 139.69, name: "Tokyo"),
        "Asia/Seoul": TimeZonePlace(latitude: 37.57, longitude: 126.98, name: "Seoul"),
        "Australia/Sydney": TimeZonePlace(latitude: -33.87, longitude: 151.21, name: "Sydney"),
        "Pacific/Auckland": TimeZonePlace(latitude: -36.85, longitude: 174.76, name: "Auckland")
    ]
}
