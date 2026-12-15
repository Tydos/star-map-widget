// Shows tonight's planets as small one-line chips in a grid.
import SwiftUI

public struct PlanetChips: View {
    let planets: [PlanetSighting]
    let columns: Int
    @Environment(\.nightPalette) private var palette

    public init(planets: [PlanetSighting], columns: Int) {
        self.planets = planets
        self.columns = columns
    }

    public var body: some View {
        if planets.isEmpty {
            Text("No bright planets tonight")
                .foregroundStyle(palette.text.opacity(0.6))
        } else {
            Grid(alignment: .leading, horizontalSpacing: 4, verticalSpacing: 4) {
                ForEach(rows.indices, id: \.self) { rowIndex in
                    GridRow {
                        ForEach(rows[rowIndex], id: \.name) { planet in
                            PlanetChip(planet: planet)
                        }
                    }
                }
            }
        }
    }

    // Splits the planets into rows of `columns` chips each (a plain grid, since widgets cannot use lazy grids).
    private var rows: [[PlanetSighting]] {
        let count = max(1, columns)
        var result: [[PlanetSighting]] = []
        var index = 0
        while index < planets.count {
            let end = min(index + count, planets.count)
            result.append(Array(planets[index..<end]))
            index = end
        }
        return result
    }
}

// One planet: a colored dot, its name, and where it is now or when it rises.
private struct PlanetChip: View {
    let planet: PlanetSighting
    @Environment(\.nightPalette) private var palette

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(PlanetPalette.color(forName: planet.name))
                .frame(width: 6, height: 6)
            label
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.chipBackground, in: RoundedRectangle(cornerRadius: 6))
        .opacity(isUpNow ? 1.0 : 0.7)
    }

    // One Text per chip so the whole line shrinks together when space is tight.
    private var label: Text {
        switch planet.status {
        case .upNow(let direction, let altitude):
            let name = Text(planet.name).fontWeight(.semibold)
            return Text("\(name) \(direction) \(altitude)\u{00B0}")
                .monospacedDigit()
                .foregroundColor(palette.bright)
        case .rises(let date):
            let arrow = Text(Image(systemName: "arrow.up"))
            return Text("\(planet.name) \(arrow) \(NightFormat.time(date))")
                .monospacedDigit()
                .foregroundColor(palette.text)
        }
    }

    private var isUpNow: Bool {
        if case .upNow = planet.status {
            return true
        }
        return false
    }
}
