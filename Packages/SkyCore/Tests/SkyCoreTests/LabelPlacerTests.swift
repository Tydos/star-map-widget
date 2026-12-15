// Checks that a label is skipped when its spot is already taken.
import CoreGraphics
import Testing
@testable import SkyCore

struct LabelPlacerTests {
    @Test func secondLabelInSameSpotIsSkipped() {
        let context = CGContext(data: nil, width: 100, height: 100, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        var placer = LabelPlacer()
        let spot = CGPoint(x: 20, y: 50)
        let first = placer.place("Vega", at: spot, size: 10, color: MapPalette.starName, centered: false, in: context)
        let second = placer.place("Vega", at: spot, size: 10, color: MapPalette.starName, centered: false, in: context)
        #expect(first)
        #expect(!second)
    }
}
