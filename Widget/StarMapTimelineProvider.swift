// Tells macOS when to redraw the widget: every 30 minutes for the next 6 hours, always a night sky.
import SkyCore
import WidgetKit

struct StarMapEntry: TimelineEntry {
    let date: Date
    let location: ObserverLocation
    let summary: NightSummary

    init(date: Date, location: ObserverLocation) {
        self.date = date
        self.location = location
        self.summary = NightSummaryBuilder.make(skyTime: NightSkyTime.timeToDraw(for: date), location: location)
    }

    // The sky time actually drawn: 9 pm during the day, the real time at night.
    var skyTime: Date {
        return NightSkyTime.timeToDraw(for: date)
    }
}

struct StarMapTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> StarMapEntry {
        return StarMapEntry(date: Date(), location: ObserverLocation.fromTimeZone())
    }

    func getSnapshot(in context: Context, completion: @escaping (StarMapEntry) -> Void) {
        completion(StarMapEntry(date: Date(), location: WidgetLocationReader.currentLocation()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StarMapEntry>) -> Void) {
        let location = WidgetLocationReader.currentLocation()
        let now = Date()
        var entries: [StarMapEntry] = []
        for step in 0..<12 {
            let entryDate = now.addingTimeInterval(Double(step) * 30.0 * 60.0)
            entries.append(StarMapEntry(date: entryDate, location: location))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}
