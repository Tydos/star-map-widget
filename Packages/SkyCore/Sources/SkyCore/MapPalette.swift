// The colors of the star map, in the spirit of planetarium apps like Stellarium.
import CoreGraphics

enum MapPalette {
    static let skyCenter = CGColor(red: 0.02, green: 0.03, blue: 0.09, alpha: 1.0)
    static let skyMiddle = CGColor(red: 0.03, green: 0.05, blue: 0.12, alpha: 1.0)
    static let horizonGlow = CGColor(red: 0.07, green: 0.14, blue: 0.26, alpha: 1.0)
    static let ground = CGColor(red: 0.03, green: 0.04, blue: 0.035, alpha: 1.0)
    static let groundEdge = CGColor(red: 0.08, green: 0.10, blue: 0.075, alpha: 1.0)
    static let horizonLine = CGColor(red: 0.30, green: 0.50, blue: 0.45, alpha: 0.9)
    static let grid = CGColor(red: 0.35, green: 0.45, blue: 0.75, alpha: 0.18)
    static let constellationLine = CGColor(red: 0.20, green: 0.45, blue: 0.85, alpha: 0.55)
    static let constellationName = CGColor(red: 0.45, green: 0.65, blue: 0.95, alpha: 0.75)
    static let starName = CGColor(red: 0.70, green: 0.80, blue: 1.0, alpha: 0.9)
    static let compass = CGColor(red: 0.95, green: 0.45, blue: 0.25, alpha: 1.0)
    static let clear = CGColor(red: 0, green: 0, blue: 0, alpha: 0)
}
