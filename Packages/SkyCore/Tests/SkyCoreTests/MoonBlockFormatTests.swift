// Checks the short next-phases text used by the moon block.
import Foundation
import Testing
@testable import SkyCore

struct MoonBlockFormatTests {
    @Test func missingDatesShowDashes() {
        let text = NightFormat.nextPhasesShort(full: nil, new: nil)
        #expect(text == "Full \u{2014} \u{00B7} New \u{2014}")
    }

    @Test func datesUseShortMonthAndDay() {
        let full = Date(timeIntervalSince1970: 1_766_491_200)
        let text = NightFormat.nextPhasesShort(full: full, new: nil)
        #expect(text.hasPrefix("Full \(NightFormat.day(full)) \u{00B7} New"))
    }
}
