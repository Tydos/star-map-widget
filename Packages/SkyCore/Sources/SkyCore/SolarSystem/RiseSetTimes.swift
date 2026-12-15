// Finds the moments when a body crosses a set height above the horizon, such as sunset or moonrise.
import Foundation

public struct HorizonCrossing {
    public let date: Date
    public let isRising: Bool
}

public enum RiseSetTimes {
    // Height above the horizon in degrees right now, using today's sky grid.
    public static func altitude(of body: SolarSystemBody, at date: Date, location: ObserverLocation) -> HorizonPosition {
        let coordinate = body.skyCoordinate(on: date, ofDate: true)
        let siderealTime = AstroTime.localSiderealDegrees(for: date, longitude: location.longitude)
        return SkyProjection.horizonPosition(
            rightAscension: coordinate.rightAscension,
            declination: coordinate.declination,
            localSiderealTime: siderealTime,
            latitude: location.latitude
        )
    }

    // The height that counts as "rising": includes the bending of light by air and the size of the disk.
    // The Moon's value depends on its distance (Meeus, Astronomical Algorithms, chapter 15).
    public static func standardHeight(for body: SolarSystemBody, at date: Date) -> Double {
        switch body {
        case .sun:
            return -0.8333
        case .moon:
            let distance = MoonPosition.geocentric(on: date).distance
            let parallax = SkyProjection.degrees(asin(1.0 / distance))
            return 0.7275 * parallax - 0.5667
        default:
            return -0.5667
        }
    }

    // Every crossing of `height` between start and end, checked every 10 minutes and then narrowed down.
    public static func crossings(of body: SolarSystemBody, location: ObserverLocation, from start: Date, to end: Date, height: Double? = nil) -> [HorizonCrossing] {
        let step: TimeInterval = 600
        let targetHeight = height ?? standardHeight(for: body, at: start)
        func above(_ date: Date) -> Double {
            return altitude(of: body, at: date, location: location).altitude - targetHeight
        }

        var results: [HorizonCrossing] = []
        var earlier = start
        var earlierValue = above(earlier)
        while earlier < end {
            let later = min(earlier.addingTimeInterval(step), end)
            let laterValue = above(later)
            if (earlierValue < 0) != (laterValue < 0) {
                let moment = narrowDown(from: earlier, to: later, startsBelow: earlierValue < 0, above: above)
                results.append(HorizonCrossing(date: moment, isRising: earlierValue < 0))
            }
            earlier = later
            earlierValue = laterValue
        }
        return results
    }

    static func narrowDown(from start: Date, to end: Date, startsBelow: Bool, above: (Date) -> Double) -> Date {
        var low = start
        var high = end
        for _ in 0..<20 {
            let middle = low.addingTimeInterval(high.timeIntervalSince(low) / 2)
            let middleBelow = above(middle) < 0
            if middleBelow == startsBelow {
                low = middle
            } else {
                high = middle
            }
        }
        return low.addingTimeInterval(high.timeIntervalSince(low) / 2)
    }
}
