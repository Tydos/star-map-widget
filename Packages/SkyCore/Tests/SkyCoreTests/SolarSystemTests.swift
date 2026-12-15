// Checks Sun, Moon, and planet positions, rise and set times, and Moon phases against JPL and US Naval Observatory values.
import Foundation
import Testing
@testable import SkyCore

struct SolarSystemTests {
    var midnightUTC: Date {
        return utcTime(month: 12, day: 15, hour: 0, minute: 0)
    }
    let newYork = ObserverLocation(latitude: 40.71, longitude: -74.01, placeName: "New York")
    let newYorkCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }()

    func separation(_ a: SkyCoordinate, _ ra: Double, _ dec: Double) -> Double {
        let r = SkyProjection.radians
        let cosine = sin(r(a.declination)) * sin(r(dec)) + cos(r(a.declination)) * cos(r(dec)) * cos(r(a.rightAscension - ra))
        return SkyProjection.degrees(acos(min(1, cosine)))
    }

    func newYorkTime(day: Int, hour: Int, minute: Int) -> Date {
        return newYorkCalendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    func utcTime(month: Int, day: Int, hour: Int, minute: Int) -> Date {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        return utc.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    // JPL Horizons, geocentric positions for 2026-12-15 00:00 UTC.
    @Test func positionsMatchJPL() {
        let expected: [(SolarSystemBody, Double, Double, Double)] = [
            (.sun, 261.98339, -23.23102, 0.1),
            (.moon, 329.34344, -11.94371, 0.5),
            (.mercury, 251.39917, -22.45559, 1.0),
            (.venus, 216.05151, -11.33630, 1.0),
            (.mars, 158.90373, 11.79443, 1.0),
            (.jupiter, 149.16313, 13.44334, 1.0),
            (.saturn, 7.94544, 0.67811, 1.0)
        ]
        for (body, ra, dec, tolerance) in expected {
            let error = separation(body.skyCoordinate(on: midnightUTC), ra, dec)
            #expect(error < tolerance, "\(body.name) is off by \(error) degrees")
        }
    }

    // US Naval Observatory: New York, Dec 15 2026, sunset 16:30, moonrise 11:17, moonset 22:47.
    @Test func riseAndSetTimesMatchNavalObservatory() {
        let start = newYorkTime(day: 15, hour: 0, minute: 0)
        let end = newYorkTime(day: 15, hour: 23, minute: 59)

        let sun = RiseSetTimes.crossings(of: .sun, location: newYork, from: start, to: end)
        let sunset = sun.first { !$0.isRising }!.date
        #expect(abs(sunset.timeIntervalSince(newYorkTime(day: 15, hour: 16, minute: 30))) < 120)

        let moon = RiseSetTimes.crossings(of: .moon, location: newYork, from: start, to: end)
        let moonrise = moon.first { $0.isRising }!.date
        let moonset = moon.first { !$0.isRising }!.date
        #expect(abs(moonrise.timeIntervalSince(newYorkTime(day: 15, hour: 11, minute: 17))) < 600)
        #expect(abs(moonset.timeIntervalSince(newYorkTime(day: 15, hour: 22, minute: 47))) < 600)
    }

    // JPL Horizons: 28.73% lit at 2026-12-15 00:00 UTC. Naval Observatory: First Quarter Dec 17 05:42 UTC, Full Moon Dec 24 01:28 UTC.
    @Test func moonPhaseMatchesReferences() {
        let phase = MoonPhase.at(midnightUTC)
        #expect(abs(phase.illuminatedFraction - 0.2873) < 0.02)
        #expect(phase.name == "Waxing Crescent")

        let firstQuarter = PrincipalPhase.firstQuarter.next(after: midnightUTC)!
        #expect(abs(firstQuarter.timeIntervalSince(utcTime(month: 12, day: 17, hour: 5, minute: 42))) < 1800)
        let full = PrincipalPhase.full.next(after: midnightUTC)!
        #expect(abs(full.timeIntervalSince(utcTime(month: 12, day: 24, hour: 1, minute: 28))) < 1800)
    }
}
