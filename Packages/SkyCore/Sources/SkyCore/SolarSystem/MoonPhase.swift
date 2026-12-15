// How much of the Moon is lit, what the phase is called, and when the next main phases happen.
import Foundation

public struct MoonPhase {
    // Fraction of the Moon's face that is lit, 0 to 1.
    public let illuminatedFraction: Double
    // How far the Moon is ahead of the Sun along the sky, 0 to 360 degrees.
    public let angleFromSun: Double

    public var isWaxing: Bool {
        return angleFromSun < 180
    }

    public var name: String {
        if illuminatedFraction < 0.02 { return "New Moon" }
        if illuminatedFraction > 0.98 { return "Full Moon" }
        if abs(illuminatedFraction - 0.5) < 0.03 {
            return isWaxing ? "First Quarter" : "Last Quarter"
        }
        let shape = illuminatedFraction < 0.5 ? "Crescent" : "Gibbous"
        return (isWaxing ? "Waxing " : "Waning ") + shape
    }

    public static func at(_ date: Date) -> MoonPhase {
        let moon = SolarSystemBody.moon.eclipticPosition(on: date)
        let sun = SolarSystemBody.sun.eclipticPosition(on: date)
        let angle = AstroTime.normalizedDegrees(moon.longitude - sun.longitude)
        let cosSeparation = cos(SkyProjection.radians(moon.latitude)) * cos(SkyProjection.radians(angle))
        return MoonPhase(illuminatedFraction: (1 - cosSeparation) / 2, angleFromSun: angle)
    }
}

public enum PrincipalPhase: Double {
    case new = 0, firstQuarter = 90, full = 180, lastQuarter = 270

    // The first time after `date` this phase happens, searched over the next 35 days.
    public func next(after date: Date) -> Date? {
        let target = rawValue
        func offset(_ moment: Date) -> Double {
            var difference = MoonPhase.at(moment).angleFromSun - target
            if difference > 180 { difference -= 360 }
            if difference < -180 { difference += 360 }
            return difference
        }

        let step: TimeInterval = 6 * 3600
        var earlier = date
        var earlierValue = offset(earlier)
        for _ in 0..<140 {
            let later = earlier.addingTimeInterval(step)
            let laterValue = offset(later)
            let crossesTarget = earlierValue < 0 && laterValue >= 0 && laterValue - earlierValue < 90
            if crossesTarget {
                return RiseSetTimes.narrowDown(from: earlier, to: later, startsBelow: true, above: offset)
            }
            earlier = later
            earlierValue = laterValue
        }
        return nil
    }
}
