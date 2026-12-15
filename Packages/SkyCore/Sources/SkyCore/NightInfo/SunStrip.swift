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
    static let symbolColor = Color(red: 0.95, green: 0.55, blue: 0.30)
    static let textColor = Color(red: 0.82, green: 0.86, blue: 0.95)
    static let brightTextColor = Color(red: 0.95, green: 0.97, blue: 1.0)

    let symbol: String
    let value: String
    let highlighted: Bool

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: symbol)
                .foregroundStyle(SunStripItem.symbolColor)
            Text(value)
                .monospacedDigit()
                .fontWeight(highlighted ? .semibold : .regular)
                .foregroundStyle(highlighted ? SunStripItem.brightTextColor : SunStripItem.textColor)
                .lineLimit(1)
        }
    }
}
