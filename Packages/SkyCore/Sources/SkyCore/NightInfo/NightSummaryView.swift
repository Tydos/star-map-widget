// The list under the star map: tonight's sun, moon, and planets, then the coming nights.
import SwiftUI

public struct NightSummaryView: View {
    public enum Length {
        case short, medium, long
    }

    let summary: NightSummary
    let length: Length

    public init(summary: NightSummary, length: Length) {
        self.summary = summary
        self.length = length
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: length == .short ? 3 : 4) {
            SummaryRow(label: "Sunset", value: NightFormat.time(summary.sunset))
            SummaryRow(label: "Dark sky", value: NightFormat.range(summary.darkStarts, summary.darkEnds))
            if length != .short {
                SummaryRow(label: "Sunrise", value: NightFormat.time(summary.sunrise))
            }
            MoonRow(summary: summary, showTimes: length != .short)
            SummaryRow(label: "Planets", value: NightFormat.planets(summary.planets))
            if length != .short {
                SummaryRow(label: "Next", value: NightFormat.nextPhases(full: summary.nextFullMoon, new: summary.nextNewMoon))
            }
            if length == .long {
                ComingNightsView(nights: summary.comingNights, southernHemisphere: summary.southernHemisphere)
                    .padding(.top, 4)
            }
        }
        .font(length == .short ? .caption2 : .caption)
        .foregroundStyle(Color(red: 0.82, green: 0.86, blue: 0.95))
    }
}

struct SummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(label)
                .foregroundStyle(Color(red: 0.95, green: 0.55, blue: 0.30))
                .frame(width: 54, alignment: .leading)
            Text(value)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct MoonRow: View {
    let summary: NightSummary
    let showTimes: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("Moon")
                .foregroundStyle(Color(red: 0.95, green: 0.55, blue: 0.30))
                .frame(width: 54, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    MoonIcon(phase: summary.moon, southernHemisphere: summary.southernHemisphere)
                    Text("\(summary.moon.name), \(NightFormat.percent(summary.moon.illuminatedFraction))")
                }
                if showTimes {
                    Text(NightFormat.moonTimes(rise: summary.moonrise, set: summary.moonset, upAtStart: summary.moonUpAtNightStart))
                }
            }
        }
    }
}

struct MoonIcon: View {
    let phase: MoonPhase
    let southernHemisphere: Bool

    var body: some View {
        if let image = MoonGlyph.image(phase: phase, southernHemisphere: southernHemisphere, pixelSize: 40) {
            Image(decorative: image, scale: 4)
                .keepFullColor()
                .alignmentGuide(.firstTextBaseline) { dimensions in dimensions[.bottom] - 1 }
        }
    }
}

struct ComingNightsView: View {
    let nights: [NightForecast]
    let southernHemisphere: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Coming nights")
                .foregroundStyle(Color(red: 0.95, green: 0.55, blue: 0.30))
            ForEach(Array(nights.enumerated()), id: \.offset) { _, night in
                HStack(spacing: 6) {
                    Text(night.day, format: .dateTime.weekday(.abbreviated).day())
                        .frame(width: 54, alignment: .leading)
                    Text("Sunset \(NightFormat.time(night.sunset))")
                        .frame(width: 104, alignment: .leading)
                    MoonIcon(phase: night.moon, southernHemisphere: southernHemisphere)
                    Text(NightFormat.percent(night.moon.illuminatedFraction))
                }
            }
        }
    }
}
