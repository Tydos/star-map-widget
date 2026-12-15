// Picks how big and what color each star dot is drawn.
import CoreGraphics

enum StarStyle {
    // Brighter stars (smaller magnitude) get bigger dots.
    static func dotRadius(magnitude: Double, mapRadius: Double) -> Double {
        let brightness = max(0.0, 5.5 - magnitude)
        let scale = mapRadius / 160.0
        return max(0.35, brightness * 0.55 * scale)
    }

    // Blue-white for hot stars, yellow-orange for cool stars, based on the B-V color number.
    static func color(colorIndex: Double, magnitude: Double) -> CGColor {
        let warmth = max(0.0, min(1.0, (colorIndex + 0.3) / 2.0))
        let red = 0.75 + 0.25 * warmth
        let green = 0.85 - 0.15 * warmth
        let blue = 1.0 - 0.55 * warmth
        let alpha = max(0.45, min(1.0, 1.2 - magnitude * 0.12))
        return CGColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}
