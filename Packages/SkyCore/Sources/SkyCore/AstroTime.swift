// Turns a clock time into astronomy time values: Julian day and sidereal time.
import Foundation

public enum AstroTime {
    // Days since noon on January 1, 4713 BC, the standard astronomy day count.
    public static func julianDay(for date: Date) -> Double {
        let daysSince1970 = date.timeIntervalSince1970 / 86400.0
        return daysSince1970 + 2440587.5
    }

    // Sidereal time at Greenwich, in degrees (Meeus, Astronomical Algorithms, formula 12.4).
    public static func greenwichSiderealDegrees(for date: Date) -> Double {
        let julianDay = julianDay(for: date)
        let daysFromJ2000 = julianDay - 2451545.0
        let centuries = daysFromJ2000 / 36525.0
        let squaredTerm = 0.000387933 * centuries * centuries
        let cubedTerm = centuries * centuries * centuries / 38710000.0
        let degrees = 280.46061837 + 360.98564736629 * daysFromJ2000 + squaredTerm - cubedTerm
        return normalizedDegrees(degrees)
    }

    // Sidereal time where the viewer stands. Longitude is positive to the east.
    public static func localSiderealDegrees(for date: Date, longitude: Double) -> Double {
        let greenwich = greenwichSiderealDegrees(for: date)
        return normalizedDegrees(greenwich + longitude)
    }

    // Wraps any angle into the range 0 up to 360.
    public static func normalizedDegrees(_ degrees: Double) -> Double {
        let wrapped = degrees.truncatingRemainder(dividingBy: 360.0)
        if wrapped < 0 {
            return wrapped + 360.0
        }
        return wrapped
    }
}
