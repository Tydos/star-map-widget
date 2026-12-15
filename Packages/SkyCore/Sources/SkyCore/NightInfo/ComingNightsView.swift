// A small table of the next few evenings: day, sunset time, and how full the Moon is.
import SwiftUI

public struct ComingNightsView: View {
    @Environment(\.nightPalette) private var palette

    let nights: [NightForecast]
    let southernHemisphere: Bool

    public init(nights: [NightForecast], southernHemisphere: Bool) {
        self.nights = nights
        self.southernHemisphere = southernHemisphere
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Coming nights", systemImage: "calendar")
                .foregroundStyle(palette.accent)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 3) {
                ForEach(Array(nights.enumerated()), id: \.offset) { _, night in
                    GridRow {
                        Text(night.day, format: .dateTime.weekday(.abbreviated).day())
                        HStack(spacing: 3) {
                            Image(systemName: "sunset.fill")
                                .foregroundStyle(palette.accent)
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
            .foregroundStyle(palette.text.opacity(0.85))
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
