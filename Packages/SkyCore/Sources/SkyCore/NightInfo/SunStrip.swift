// One compact strip showing sunset, the dark-sky window, and sunrise with symbols.
import SwiftUI

public struct SunStrip: View {
    let summary: NightSummary

    public init(summary: NightSummary) {
        self.summary = summary
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                items
            }
            VStack(alignment: .leading, spacing: 2) {
                items
            }
        }
    }

    @ViewBuilder
    private var items: some View {
        SunStripItem(symbol: "sunset.fill", value: NightFormat.time(summary.sunset), highlighted: false)
        SunStripItem(symbol: "moon.stars.fill", value: NightFormat.compactRange(summary.darkStarts, summary.darkEnds), highlighted: true)
        SunStripItem(symbol: "sunrise.fill", value: NightFormat.time(summary.sunrise), highlighted: false)
    }
}

private struct SunStripItem: View {
    @Environment(\.nightPalette) private var palette

    let symbol: String
    let value: String
    let highlighted: Bool

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: symbol)
                .foregroundStyle(palette.accent)
            Text(value)
                .monospacedDigit()
                .fontWeight(highlighted ? .semibold : .regular)
                .foregroundStyle(highlighted ? palette.bright : palette.text)
                .lineLimit(1)
        }
    }
}
