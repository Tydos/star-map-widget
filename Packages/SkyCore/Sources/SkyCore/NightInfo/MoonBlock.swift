// One block with all Moon info: a large phase icon beside its name, tonight's times, and the next phases.
import SwiftUI

public struct MoonBlock: View {
    let summary: NightSummary
    let showTimes: Bool
    let showNextPhases: Bool

    private let textColor = Color(red: 0.82, green: 0.86, blue: 0.95)
    private let brightColor = Color(red: 0.95, green: 0.97, blue: 1.0)

    public init(summary: NightSummary, showTimes: Bool, showNextPhases: Bool) {
        self.summary = summary
        self.showTimes = showTimes
        self.showNextPhases = showNextPhases
    }

    public var body: some View {
        HStack(alignment: .center, spacing: 8) {
            phaseIcon
            VStack(alignment: .leading, spacing: 1) {
                Text(phaseLine)
                    .fontWeight(.semibold)
                    .foregroundStyle(brightColor)
                    .monospacedDigit()
                if showTimes {
                    Text(timesLine)
                        .foregroundStyle(textColor)
                        .monospacedDigit()
                }
                if showNextPhases {
                    Text(nextPhasesLine)
                        .font(.caption2)
                        .foregroundStyle(textColor.opacity(0.65))
                        .monospacedDigit()
                }
            }
            .lineLimit(1)
        }
    }

    @ViewBuilder
    private var phaseIcon: some View {
        if let image = MoonGlyph.image(phase: summary.moon, southernHemisphere: summary.southernHemisphere, pixelSize: 96) {
            Image(decorative: image, scale: 4)
                .keepFullColor()
        }
    }

    private var phaseLine: String {
        return "\(summary.moon.name) \u{00B7} \(NightFormat.percent(summary.moon.illuminatedFraction))"
    }

    private var timesLine: String {
        return NightFormat.moonTimes(rise: summary.moonrise, set: summary.moonset, upAtStart: summary.moonUpAtNightStart)
    }

    private var nextPhasesLine: String {
        return NightFormat.nextPhasesShort(full: summary.nextFullMoon, new: summary.nextNewMoon)
    }
}
