// Gets the Mac's location for the widget, falling back to the time zone when location is off.
import CoreLocation
import SkyCore

enum WidgetLocationReader {
    static func currentLocation() -> ObserverLocation {
        let manager = CLLocationManager()
        let status = manager.authorizationStatus
        let allowed = status == .authorizedAlways || status == .authorized
        if allowed, let fix = manager.location {
            return ObserverLocation(
                latitude: fix.coordinate.latitude,
                longitude: fix.coordinate.longitude,
                placeName: "Your location"
            )
        }
        return ObserverLocation.fromTimeZone()
    }
}
