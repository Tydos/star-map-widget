// The list beside or under the star map: sun times, Moon, planets, and on the long version the coming nights.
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
        VStack(alignment: .leading, spacing: length == .short ? 5 : 8) {
            SunStrip(summary: summary)
            MoonBlock(summary: summary, showTimes: length != .short, showNextPhases: length != .short)
            PlanetChips(planets: shownPlanets, columns: length == .short ? 1 : 2)
            if length == .long {
                ComingNightsView(nights: summary.comingNights, southernHemisphere: summary.southernHemisphere)
                    .padding(.top, 4)
            }
        }
        .font(length == .short ? .caption2 : .caption)
    }

    // The short list only has room for the first two planets.
    var shownPlanets: [PlanetSighting] {
        if length == .short {
            return Array(summary.planets.prefix(2))
        }
        return summary.planets
    }
}
