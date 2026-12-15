// Turns a direction in degrees into a short compass word like "NE".
import Foundation

public enum CompassDirection {
    public static func name(forAzimuth azimuth: Double) -> String {
        let names = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((AstroTime.normalizedDegrees(azimuth) + 22.5) / 45.0) % 8
        return names[index]
    }
}
