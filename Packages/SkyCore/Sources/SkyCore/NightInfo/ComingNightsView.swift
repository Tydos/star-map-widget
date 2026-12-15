// A small table of the next few evenings: day, sunset time, and how full the Moon is.
import SwiftUI

struct ComingNightsView: View {
    static let accent = Color(red: 0.95, green: 0.55, blue: 0.30)
    static let textColor = Color(red: 0.82, green: 0.86, blue: 0.95)

    let nights: [NightForecast]
    let southernHemisphere: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Coming nights", systemImage: "calendar")
                .foregroundStyle(Self.accent)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 3) {
                ForEach(Array(nights.enumerated()), id: \.offset) { _, night in
                    GridRow {
                        Text(night.day, format: .dateTime.weekday(.abbreviated).day())
                        HStack(spacing: 3) {
                            Image(systemName: "sunset.fill")
                                .foregroundStyle(Self.accent)
                            Text(NightFormat.time(night.sunset))
                        }
                        HStack(spacing: 3) {
                            MoonIcon(phase: night.moon, southernHemisphere: southernHemisphere)
                            Text(NightFormat.percent(night.moon.illuminatedFraction))
                        }
                    }
                }
            }
            .monospacedDigit()
            .foregroundStyle(Self.textColor.opacity(0.85))
        }
    }
}

// A tiny moon-phase picture that stays in full color on the desktop.
struct MoonIcon: View {
    let phase: MoonPhase
    let southernHemisphere: Bool

    var body: some View {
        if let image = MoonGlyph.image(phase: phase, southernHemisphere: southernHemisphere, pixelSize: 40) {
            Image(decorative: image, scale: 4)
                .keepFullColor()
        }
    }
}
