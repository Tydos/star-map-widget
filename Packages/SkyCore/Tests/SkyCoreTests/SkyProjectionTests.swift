// Checks star positions and map placement with simple cases whose answers are known.
import Foundation
import Testing
@testable import SkyCore

struct SkyProjectionTests {
    @Test func polarisHeightMatchesLatitude() {
        let polaris = StarCatalog.bundled.stars.first { $0.name == "Polaris" }!
        for latitude in [20.0, 43.07, 60.0] {
            let position = SkyProjection.horizonPosition(
                rightAscension: polaris.rightAscension,
                declination: polaris.declination,
                localSiderealTime: 123.0,
                latitude: latitude
            )
            #expect(abs(position.altitude - latitude) < 1.0)
        }
    }

    @Test func overheadIsMapCenterAndEastIsLeft() {
        let center = SkyProjection.mapPoint(for: HorizonPosition(altitude: 90, azimuth: 0))
        #expect(abs(center.x) < 1e-9 && abs(center.y) < 1e-9)

        let north = SkyProjection.mapPoint(for: HorizonPosition(altitude: 0, azimuth: 0))
        #expect(abs(north.y - 1.0) < 1e-9)

        let east = SkyProjection.mapPoint(for: HorizonPosition(altitude: 0, azimuth: 90))
        #expect(abs(east.x + 1.0) < 1e-9)
    }

    @Test func catalogAndRendererWork() {
        #expect(StarCatalog.bundled.stars.count > 1000)
        #expect(StarCatalog.bundled.constellationLabels.count > 40)
        let location = ObserverLocation.fromTimeZone(TimeZone(identifier: "America/Chicago")!)
        let image = StarMapRenderer().image(date: Date(), location: location, pixelSize: 300)
        #expect(image?.width == 300)
    }
}
