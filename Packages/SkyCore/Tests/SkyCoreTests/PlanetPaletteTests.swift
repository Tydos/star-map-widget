// Checks that planet colors differ and that unknown names get the fallback color.
import CoreGraphics
import Testing
@testable import SkyCore

struct PlanetPaletteTests {
    @Test func marsAndSaturnHaveDifferentColors() {
        let mars = PlanetPalette.cgColor(forName: "Mars")
        let saturn = PlanetPalette.cgColor(forName: "Saturn")
        #expect(mars != saturn)
    }

    @Test func unknownNameGetsFallbackColor() {
        #expect(PlanetPalette.cgColor(forName: "Pluto") == PlanetPalette.fallback)
    }
}
