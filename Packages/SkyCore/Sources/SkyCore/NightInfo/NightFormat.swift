// Turns times, percentages, and planet sightings into the short text used in the list.
import Foundation

enum NightFormat {
    static func time(_ date: Date?) -> String {
        guard let date = date else {
            return "\u{2014}"
        }
        return date.formatted(date: .omitted, time: .shortened)
    }

    static func range(_ start: Date?, _ end: Date?) -> String {
        if start == nil && end == nil {
            return "\u{2014}"
        }
        return "\(time(start)) to \(time(end))"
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

    static func planets(_ sightings: [PlanetSighting]) -> String {
        if sightings.isEmpty {
            return "None tonight"
        }
        var parts: [String] = []
        for sighting in sightings {
            switch sighting.status {
            case .upNow(let direction, let altitude):
                parts.append("\(sighting.name) \(direction) \(altitude)\u{00B0}")
            case .rises(let date):
                parts.append("\(sighting.name) rises \(time(date))")
            }
        }
        return parts.joined(separator: ", ")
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

    static func nextPhases(full: Date?, new: Date?) -> String {
        return "Full moon \(day(full)), new moon \(day(new))"
    }
}
