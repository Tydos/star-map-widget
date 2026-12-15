// Loads the bundled list of bright stars and constellation lines.
import Foundation

public struct Star {
    public let rightAscension: Double
    public let declination: Double
    public let magnitude: Double
    public let colorIndex: Double
    public let name: String
}

public struct SkyCoordinate {
    public let rightAscension: Double
    public let declination: Double
}

public struct ConstellationLabel {
    public let rightAscension: Double
    public let declination: Double
    public let name: String
}

public struct StarCatalog {
    public let stars: [Star]
    public let constellationLines: [[SkyCoordinate]]
    public let constellationLabels: [ConstellationLabel]

    // The catalog shipped inside this package, loaded once.
    public static let bundled: StarCatalog = loadBundled()

    static func loadBundled() -> StarCatalog {
        guard let url = Bundle.module.url(forResource: "SkyData", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? StarCatalog(jsonData: data) else {
            return StarCatalog(stars: [], constellationLines: [], constellationLabels: [])
        }
        return catalog
    }

    public init(stars: [Star], constellationLines: [[SkyCoordinate]], constellationLabels: [ConstellationLabel]) {
        self.stars = stars
        self.constellationLines = constellationLines
        self.constellationLabels = constellationLabels
    }

    // Reads the compact file: stars are [ra, dec, magnitude, color, name], lines are lists of [ra, dec], labels are [ra, dec, name].
    public init(jsonData: Data) throws {
        let file = try JSONDecoder().decode(SkyDataFile.self, from: jsonData)

        var stars: [Star] = []
        for row in file.stars {
            let star = Star(
                rightAscension: row.rightAscension,
                declination: row.declination,
                magnitude: row.magnitude,
                colorIndex: row.colorIndex,
                name: row.name
            )
            stars.append(star)
        }

        var lines: [[SkyCoordinate]] = []
        for path in file.lines {
            var points: [SkyCoordinate] = []
            for pair in path where pair.count == 2 {
                points.append(SkyCoordinate(rightAscension: pair[0], declination: pair[1]))
            }
            lines.append(points)
        }

        var labels: [ConstellationLabel] = []
        for row in file.labels {
            labels.append(ConstellationLabel(rightAscension: row.rightAscension, declination: row.declination, name: row.name))
        }

        self.stars = stars
        self.constellationLines = lines
        self.constellationLabels = labels
    }
}

private struct SkyDataFile: Decodable {
    let stars: [StarRow]
    let lines: [[[Double]]]
    let labels: [LabelRow]
}

private struct LabelRow: Decodable {
    let rightAscension: Double
    let declination: Double
    let name: String

    init(from decoder: Decoder) throws {
        var row = try decoder.unkeyedContainer()
        rightAscension = try row.decode(Double.self)
        declination = try row.decode(Double.self)
        name = try row.decode(String.self)
    }
}

private struct StarRow: Decodable {
    let rightAscension: Double
    let declination: Double
    let magnitude: Double
    let colorIndex: Double
    let name: String

    init(from decoder: Decoder) throws {
        var row = try decoder.unkeyedContainer()
        rightAscension = try row.decode(Double.self)
        declination = try row.decode(Double.self)
        magnitude = try row.decode(Double.self)
        colorIndex = try row.decode(Double.self)
        name = try row.decode(String.self)
    }
}
