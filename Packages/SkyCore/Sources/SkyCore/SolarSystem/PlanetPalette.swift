// The one place that says which color each bright planet is drawn in.
import CoreGraphics
import SwiftUI

public enum PlanetPalette {
    static let fallback = CGColor(red: 0.95, green: 0.82, blue: 0.50, alpha: 1)

    public static func cgColor(forName name: String) -> CGColor {
        switch name {
        case "Mercury": return CGColor(red: 0.80, green: 0.78, blue: 0.75, alpha: 1)
        case "Venus": return CGColor(red: 1.00, green: 0.97, blue: 0.85, alpha: 1)
        case "Mars": return CGColor(red: 1.00, green: 0.45, blue: 0.30, alpha: 1)
        case "Jupiter": return CGColor(red: 1.00, green: 0.90, blue: 0.70, alpha: 1)
        case "Saturn": return fallback
        default: return fallback
        }
    }

    public static func color(forName name: String) -> Color {
        return Color(cgColor: cgColor(forName: name))
    }
}
