// Builds and draws the small "Live" or "Tonight" time caption on the star map's ground ring.
import CoreGraphics
import Foundation

public enum MapCaption {
    static let color = CGColor(red: 0.70, green: 0.78, blue: 0.95, alpha: 0.85)
    static let liveWindowSeconds: TimeInterval = 120
    static let smallestReadableSize: CGFloat = 10

    // Says "Live" when the map shows about now, otherwise "Tonight", followed by the short local time.
    public static func text(skyTime: Date, now: Date, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        formatter.timeZone = calendar.timeZone
        formatter.locale = .current
        let time = formatter.string(from: skyTime)

        let secondsApart = abs(skyTime.timeIntervalSince(now))
        if secondsApart <= liveWindowSeconds {
            return "Live · " + time
        }
        return "Tonight · " + time
    }

    // Draws the caption along the ring at the 4:30 spot, between the S and W letters.
    static func draw(_ text: String, context: CGContext, center: CGPoint, skyRadius: Double, outerRadius: Double) {
        let gap = (skyRadius + outerRadius) / 2.0
        let size = CGFloat((outerRadius - skyRadius) * 0.42)
        if size < smallestReadableSize {
            return
        }
        let width = MapText.frame(text, at: .zero, size: size, centered: true).width
        if width > gap * 0.6 {
            return
        }

        let angle = -Double.pi / 4.0
        let point = CGPoint(x: center.x + gap * cos(angle), y: center.y + gap * sin(angle))
        context.saveGState()
        context.translateBy(x: point.x, y: point.y)
        context.rotate(by: CGFloat(Double.pi / 4.0))
        MapText.draw(text, at: .zero, size: size, color: color, centered: true, in: context)
        context.restoreGState()
    }
}
