// Asks macOS for location access so the widget can draw the sky for where you are.
import CoreLocation
import SkyCore
import SwiftUI

@MainActor
final class LocationPermission: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var location: ObserverLocation = ObserverLocation.fromTimeZone()
    @Published var statusText: String = "Checking location..."
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        let status = manager.authorizationStatus
        if status == .authorizedAlways || status == .authorized {
            statusText = "Using your Mac's location."
        }
    }

    func request() {
        manager.requestAlwaysAuthorization()
        manager.requestLocation()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            if status == .authorizedAlways || status == .authorized {
                self.statusText = "Using your Mac's location."
                manager.requestLocation()
            } else {
                self.statusText = "Location is off. Using your time zone instead."
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last else {
            return
        }
        Task { @MainActor in
            self.location = ObserverLocation(
                latitude: fix.coordinate.latitude,
                longitude: fix.coordinate.longitude,
                placeName: "Your location"
            )
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.statusText = "Could not get location. Using your time zone instead."
        }
    }
}
