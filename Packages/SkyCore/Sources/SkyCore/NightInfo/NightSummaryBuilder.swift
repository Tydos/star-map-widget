// Works out tonight's sunset, darkness, moon, and planet times, plus a short look at the coming nights.
import Foundation

public enum NightSummaryBuilder {
    public static func make(skyTime: Date, location: ObserverLocation, calendar: Calendar = .current) -> NightSummary {
        let eveningNoon = noonBeforeNight(containing: skyTime, calendar: calendar)
        let nextNoon = eveningNoon.addingTimeInterval(24 * 3600)

        let sunEvents = RiseSetTimes.crossings(of: .sun, location: location, from: eveningNoon, to: nextNoon)
        let sunset = sunEvents.first { !$0.isRising }?.date
        let sunrise = sunEvents.first { $0.isRising && $0.date > (sunset ?? eveningNoon) }?.date

        let darkEvents = RiseSetTimes.crossings(of: .sun, location: location, from: eveningNoon, to: nextNoon, height: -18)
        let darkStarts = darkEvents.first { !$0.isRising }?.date
        let darkEnds = darkEvents.first { $0.isRising && $0.date > (darkStarts ?? eveningNoon) }?.date

        let nightStart = sunset ?? eveningNoon
        let nightEnd = sunrise ?? nextNoon
        let moonEvents = RiseSetTimes.crossings(of: .moon, location: location, from: nightStart, to: nightEnd)
        let moonUpAtNightStart = RiseSetTimes.altitude(of: .moon, at: nightStart, location: location).altitude > 0

        return NightSummary(
            sunset: sunset,
            darkStarts: darkStarts,
            darkEnds: darkEnds,
            sunrise: sunrise,
            moon: MoonPhase.at(skyTime),
            moonrise: moonEvents.first { $0.isRising }?.date,
            moonset: moonEvents.first { !$0.isRising }?.date,
            moonUpAtNightStart: moonUpAtNightStart,
            planets: planetsTonight(skyTime: skyTime, location: location, morning: sunrise ?? nextNoon),
            nextFullMoon: PrincipalPhase.full.next(after: skyTime),
            nextNewMoon: PrincipalPhase.new.next(after: skyTime),
            comingNights: comingNights(after: eveningNoon, location: location, calendar: calendar),
            southernHemisphere: location.latitude < 0
        )
    }

    // The noon that starts the night `date` belongs to (so 2 am still counts as last night).
    static func noonBeforeNight(containing date: Date, calendar: Calendar) -> Date {
        let shifted = date.addingTimeInterval(-12 * 3600)
        let day = calendar.startOfDay(for: shifted)
        return calendar.date(byAdding: .hour, value: 12, to: day) ?? shifted
    }

    // Planets above the horizon now, or rising later before the morning sky gets bright.
    static func planetsTonight(skyTime: Date, location: ObserverLocation, morning: Date) -> [PlanetSighting] {
        var sightings: [PlanetSighting] = []
        let lastUsefulRise = morning.addingTimeInterval(-45 * 60)
        for planet in SolarSystemBody.planets {
            let position = RiseSetTimes.altitude(of: planet, at: skyTime, location: location)
            if position.altitude > 0 {
                let direction = CompassDirection.name(forAzimuth: position.azimuth)
                sightings.append(PlanetSighting(name: planet.name, status: .upNow(direction: direction, altitude: Int(position.altitude.rounded()))))
                continue
            }
            if skyTime < lastUsefulRise {
                let events = RiseSetTimes.crossings(of: planet, location: location, from: skyTime, to: lastUsefulRise)
                if let rise = events.first(where: { $0.isRising }) {
                    sightings.append(PlanetSighting(name: planet.name, status: .rises(at: rise.date)))
                }
            }
        }
        return sightings.sorted(by: risesLater)
    }

    // Planets already up come first, then the rest in the order they rise.
    static func risesLater(_ first: PlanetSighting, _ second: PlanetSighting) -> Bool {
        switch (first.status, second.status) {
        case (.upNow, .rises):
            return true
        case (.rises(let a), .rises(let b)):
            return a < b
        default:
            return false
        }
    }

    // Sunset and moon phase for each of the next five evenings.
    static func comingNights(after eveningNoon: Date, location: ObserverLocation, calendar: Calendar) -> [NightForecast] {
        var nights: [NightForecast] = []
        for dayOffset in 1...5 {
            guard let noon = calendar.date(byAdding: .day, value: dayOffset, to: eveningNoon) else {
                continue
            }
            let evening = noon.addingTimeInterval(12 * 3600)
            let events = RiseSetTimes.crossings(of: .sun, location: location, from: noon, to: evening)
            let sunset = events.first { !$0.isRising }?.date
            let moon = MoonPhase.at(sunset ?? noon.addingTimeInterval(9 * 3600))
            nights.append(NightForecast(day: noon, sunset: sunset, moon: moon))
        }
        return nights
    }
}
