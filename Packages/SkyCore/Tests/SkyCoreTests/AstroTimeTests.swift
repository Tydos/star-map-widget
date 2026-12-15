// Checks sidereal time against the worked examples in Meeus, Astronomical Algorithms, chapter 12.
import Foundation
import Testing
@testable import SkyCore

struct AstroTimeTests {
    func utcDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    @Test func siderealTimeAtMidnight() {
        let degrees = AstroTime.greenwichSiderealDegrees(for: utcDate(1987, 4, 10, 0, 0))
        #expect(abs(degrees - 197.693195) < 0.001)
    }

    @Test func siderealTimeInTheEvening() {
        let degrees = AstroTime.greenwichSiderealDegrees(for: utcDate(1987, 4, 10, 19, 21))
        #expect(abs(degrees - 128.7378734) < 0.001)
    }
}
