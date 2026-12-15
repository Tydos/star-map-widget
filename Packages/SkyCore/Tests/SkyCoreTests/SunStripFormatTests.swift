// Checks the short en dash time range used by the sun strip.
import Foundation
import Testing
@testable import SkyCore

@Test func compactRangeBothMissingShowsEmDash() {
    #expect(NightFormat.compactRange(nil, nil) == "\u{2014}")
}

@Test func compactRangeJoinsTimesWithEnDash() {
    let start = Date(timeIntervalSince1970: 1_700_000_000)
    let end = start.addingTimeInterval(11 * 3600)
    let expected = NightFormat.time(start) + "\u{2013}" + NightFormat.time(end)
    #expect(NightFormat.compactRange(start, end) == expected)
}

@Test func compactRangeOneMissingShowsEmDashOnThatSide() {
    let start = Date(timeIntervalSince1970: 1_700_000_000)
    let expected = NightFormat.time(start) + "\u{2013}\u{2014}"
    #expect(NightFormat.compactRange(start, nil) == expected)
}
