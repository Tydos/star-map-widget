// What the widget shows: the round star map, with the nightly list beside or below it on bigger sizes.
import SkyCore
import SwiftUI
import WidgetKit

struct StarMapWidgetView: View {
    let entry: StarMapEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .containerBackground(for: .widget) {
                Color(red: 0.02, green: 0.03, blue: 0.08)
            }
    }

    @ViewBuilder
    var content: some View {
        switch family {
        case .systemSmall:
            StarMapImage(date: entry.skyTime, location: entry.location)
        case .systemMedium:
            HStack(spacing: 10) {
                StarMapImage(date: entry.skyTime, location: entry.location)
                NightSummaryView(summary: entry.summary, length: .short)
                Spacer(minLength: 0)
            }
        case .systemLarge:
            VStack(spacing: 8) {
                StarMapImage(date: entry.skyTime, location: entry.location)
                NightSummaryView(summary: entry.summary, length: .medium)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        default:
            HStack(spacing: 14) {
                StarMapImage(date: entry.skyTime, location: entry.location)
                NightSummaryView(summary: entry.summary, length: .long)
                Spacer(minLength: 0)
            }
        }
    }
}

struct StarMapImage: View {
    let date: Date
    let location: ObserverLocation

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            if let image = StarMapRenderer().image(date: date, location: location, pixelSize: Int(side * 2)) {
                Image(decorative: image, scale: 2)
                    .keepFullColor()
                    .frame(width: side, height: side)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
