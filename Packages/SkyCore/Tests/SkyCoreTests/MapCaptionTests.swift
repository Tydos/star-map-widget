// Checks the map caption wording and that the renderer still makes an image with a caption.
import Foundation
import Testing
@testable import SkyCore

struct MapCaptionTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        calendar.locale = Locale(identifier: "en_US")
        return calendar
    }()

    func localDate(hour: Int, minute: Int) -> Date {
        return calendar.date(from: DateComponents(year: 2026, month: 12, day: 15, hour: hour, minute: minute))!
    }

    @Test func sameTimeIsLive() {
        let now = localDate(hour: 21, minute: 12)
        let caption = MapCaption.text(skyTime: now, now: now, calendar: calendar)
        #expect(caption.hasPrefix("Live"))
    }

    @Test func ninePMAtNoonIsTonight() {
        let caption = MapCaption.text(skyTime: localDate(hour: 21, minute: 0), now: localDate(hour: 12, minute: 0), calendar: calendar)
        #expect(caption.hasPrefix("Tonight"))
        #expect(caption.contains("9:00"))
    }

    @Test func rendererDrawsWithCaption() {
        let location = ObserverLocation(latitude: 40.7, longitude: -74.0, placeName: "New York")
        let image = StarMapRenderer().image(date: localDate(hour: 21, minute: 0), location: location, pixelSize: 600, caption: "Tonight · 9:00 PM")
        #expect(image != nil)
    }
}
