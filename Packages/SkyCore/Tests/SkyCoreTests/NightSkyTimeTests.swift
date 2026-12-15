// Checks that daytime switches to 9 pm and nighttime stays as it is.
import Foundation
import Testing
@testable import SkyCore

struct NightSkyTimeTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    func localDate(hour: Int, minute: Int) -> Date {
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: hour, minute: minute))!
    }

    @Test func noonBecomesNinePM() {
        let drawn = NightSkyTime.timeToDraw(for: localDate(hour: 12, minute: 0), calendar: calendar)
        #expect(drawn == localDate(hour: 21, minute: 0))
    }

    @Test func lateEveningStaysTheSame() {
        let evening = localDate(hour: 23, minute: 30)
        #expect(NightSkyTime.timeToDraw(for: evening, calendar: calendar) == evening)
    }
}
