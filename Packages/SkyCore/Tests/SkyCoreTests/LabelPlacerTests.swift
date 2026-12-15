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

struct LabelPlacerSideTests {
    @Test func takenRightSideMovesLabelElsewhere() {
        let context = CGContext(data: nil, width: 200, height: 200, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        var placer = LabelPlacer()
        let dot = CGPoint(x: 100, y: 100)
        placer.reserve(CGRect(x: 103, y: 90, width: 60, height: 20))
        placer.placeBeside("Saturn", dot: dot, dotRadius: 2, size: 10, color: MapPalette.starName,
                           mapCenter: dot, mapRadius: 95, in: context)
        #expect(!placer.isFree(CGRect(x: 40, y: 95, width: 50, height: 10)))
    }
}
