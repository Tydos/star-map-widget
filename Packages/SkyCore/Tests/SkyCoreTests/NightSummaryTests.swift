// Checks the nightly list for New York and for a far-north place where the Sun never rises in December.
import Foundation
import Testing
@testable import SkyCore

struct NightSummaryTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    func nineAtNight() -> Date {
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 21))!
    }

    @Test func newYorkNightHasSunsetPlanetsAndForecast() {
        let place = ObserverLocation(latitude: 40.71, longitude: -74.01, placeName: "New York")
        let summary = NightSummaryBuilder.make(skyTime: nineAtNight(), location: place, calendar: calendar)
        let expectedSunset = calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 16, minute: 30))!
        #expect(abs(summary.sunset!.timeIntervalSince(expectedSunset)) < 120)
        #expect(summary.darkStarts! > summary.sunset!)
        #expect(summary.sunrise! > summary.darkEnds!)
        #expect(summary.planets.contains { $0.name == "Saturn" })
        #expect(summary.comingNights.count == 5)

        // Naval Observatory: the Moon sets at 22:47 and does not rise again before sunrise.
        let expectedMoonset = calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: 22, minute: 47))!
        #expect(abs(summary.moonset!.timeIntervalSince(expectedMoonset)) < 600)
        #expect(summary.moonrise == nil)
        #expect(NightFormat.moonTimes(rise: nil, set: nil, upAtStart: true) == "Up all night")
    }

    @Test func polarNightHasNoSunsetAndDoesNotCrash() {
        let place = ObserverLocation(latitude: 80, longitude: 15, placeName: "Svalbard")
        let summary = NightSummaryBuilder.make(skyTime: nineAtNight(), location: place, calendar: calendar)
        #expect(summary.sunset == nil)
        #expect(summary.sunrise == nil)
    }
}
