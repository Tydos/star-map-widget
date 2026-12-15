// What the widget shows at each size: the star map plus the night's list, with a caption saying which time is drawn.
import SkyCore
import SwiftUI
import WidgetKit

struct StarMapWidgetView: View {
    let entry: StarMapEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .adaptiveNightPalette()
            .containerBackground(for: .widget) {
                Color(red: 0.02, green: 0.03, blue: 0.08)
            }
    }

    var caption: String {
        return MapCaption.text(skyTime: entry.skyTime, now: entry.date)
    }

    @ViewBuilder
    var content: some View {
        switch family {
        case .systemSmall:
            VStack(spacing: 2) {
                StarMapImage(date: entry.skyTime, location: entry.location, caption: nil)
                CaptionText(text: caption)
            }
        case .systemMedium:
            HStack(spacing: 10) {
                StarMapImage(date: entry.skyTime, location: entry.location, caption: nil)
                VStack(alignment: .leading, spacing: 5) {
                    CaptionText(text: caption)
                    NightSummaryView(summary: entry.summary, length: .short)
                }
                Spacer(minLength: 0)
            }
        case .systemLarge:
            LargeLayout(entry: entry, caption: caption)
        default:
            HStack(spacing: 16) {
                StarMapImage(date: entry.skyTime, location: entry.location, caption: caption)
                NightSummaryView(summary: entry.summary, length: .long)
                Spacer(minLength: 0)
            }
        }
    }
}

// Large size: a big map with the time and sun times beside it, then the Moon and planets across the bottom.
struct LargeLayout: View {
    let entry: StarMapEntry
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                StarMapImage(date: entry.skyTime, location: entry.location, caption: nil)
                    .frame(width: 205, height: 205)
                VStack(alignment: .leading, spacing: 8) {
                    CaptionText(text: caption)
                    SunStrip(summary: entry.summary)
                }
            }
            MoonBlock(summary: entry.summary, showTimes: true, showNextPhases: true)
            PlanetChips(planets: entry.summary.planets, columns: 2)
            Spacer(minLength: 0)
        }
        .font(.caption)
    }
}

// The small "Tonight · 9:00 PM" note shown when the map is too small to carry it.
struct CaptionText: View {
    let text: String
    @Environment(\.nightPalette) private var palette

    var body: some View {
        Text(text)
            .font(.caption2)
            .monospacedDigit()
            .foregroundStyle(palette.muted.opacity(0.85))
            .lineLimit(1)
    }
}

struct StarMapImage: View {
    let date: Date
    let location: ObserverLocation
    let caption: String?

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            if let image = StarMapRenderer().image(date: date, location: location, pixelSize: Int(side * 2), caption: caption) {
                Image(decorative: image, scale: 2)
                    .keepFullColor()
                    .frame(width: side, height: side)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}
