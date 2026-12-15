// Turns times, percentages, and planet sightings into the short text used in the list.
import Foundation

enum NightFormat {
    static func time(_ date: Date?) -> String {
        guard let date = date else {
            return "\u{2014}"
        }
        return date.formatted(date: .omitted, time: .shortened)
    }

    // Short range with an en dash, like "6:08 PM–5:34 AM".
    static func compactRange(_ start: Date?, _ end: Date?) -> String {
        if start == nil && end == nil {
            return "\u{2014}"
        }
        return "\(time(start))\u{2013}\(time(end))"
    }

    static func day(_ date: Date?) -> String {
        guard let date = date else {
            return "\u{2014}"
        }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    static func percent(_ fraction: Double) -> String {
        return "\(Int((fraction * 100).rounded()))%"
    }

    // Moon events during the night, in the order they happen.
    static func moonTimes(rise: Date?, set: Date?, upAtStart: Bool) -> String {
        var events: [(Date, String)] = []
        if let rise = rise {
            events.append((rise, "Rises \(time(rise))"))
        }
        if let set = set {
            events.append((set, "Sets \(time(set))"))
        }
        if events.isEmpty {
            return upAtStart ? "Up all night" : "Not up tonight"
        }
        events.sort { $0.0 < $1.0 }
        var words: [String] = []
        for (index, event) in events.enumerated() {
            words.append(index == 0 ? event.1 : event.1.lowercased())
        }
        return words.joined(separator: ", ")
    }

    // Short form for the moon block, e.g. "Full Dec 23 · New Jan 7".
    static func nextPhasesShort(full: Date?, new: Date?) -> String {
        return "Full \(day(full)) \u{00B7} New \(day(new))"
    }
}
