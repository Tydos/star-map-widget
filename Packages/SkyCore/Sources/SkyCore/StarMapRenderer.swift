// Draws the night sky for a place and time as a round star map image.
import CoreGraphics
import Foundation

public struct StarMapRenderer {
    let catalog: StarCatalog

    public init(catalog: StarCatalog = .bundled) {
        self.catalog = catalog
    }

    // Returns a square image of the sky, `pixelSize` pixels wide, with an optional time caption on the ring.
    public func image(date: Date, location: ObserverLocation, pixelSize: Int, caption: String? = nil) -> CGImage? {
        guard let context = CGContext(
            data: nil,
            width: pixelSize,
            height: pixelSize,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        let size = Double(pixelSize)
        let center = CGPoint(x: size / 2.0, y: size / 2.0)
        let outerRadius = size / 2.0
        let skyRadius = outerRadius * 0.86
        let siderealTime = AstroTime.localSiderealDegrees(for: date, longitude: location.longitude)

        let toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double) = { rightAscension, declination in
            let position = SkyProjection.horizonPosition(
                rightAscension: rightAscension,
                declination: declination,
                localSiderealTime: siderealTime,
                latitude: location.latitude
            )
            let mapPoint = SkyProjection.mapPoint(for: position)
            let point = CGPoint(x: center.x + mapPoint.x * skyRadius, y: center.y + mapPoint.y * skyRadius)
            return (point, position.altitude)
        }

        SkyBackdrop.drawGround(context: context, center: center, skyRadius: skyRadius, outerRadius: outerRadius)
        SkyBackdrop.drawSky(context: context, center: center, radius: skyRadius)
        SkyBackdrop.drawGrid(context: context, center: center, radius: skyRadius)

        context.saveGState()
        context.addEllipse(in: SkyBackdrop.circle(center: center, radius: skyRadius))
        context.clip()
        var labels = LabelPlacer()
        drawConstellationLines(context: context, mapRadius: skyRadius, toCanvas: toCanvas)
        EclipticLine.draw(date: date, mapRadius: skyRadius, context: context, toCanvas: toCanvas)
        let namedStars = drawStars(context: context, mapRadius: skyRadius, toCanvas: toCanvas)
        SolarSystemLayer.draw(date: date, center: center, mapRadius: skyRadius, labels: &labels, context: context, toCanvas: toCanvas)
        drawStarNames(namedStars, context: context, center: center, mapRadius: skyRadius, labels: &labels)
        drawConstellationNames(context: context, mapRadius: skyRadius, labels: &labels, toCanvas: toCanvas)
        context.restoreGState()

        SkyBackdrop.drawHorizonLine(context: context, center: center, radius: skyRadius)
        drawDirections(context: context, center: center, skyRadius: skyRadius, outerRadius: outerRadius)
        if let caption = caption {
            MapCaption.draw(caption, context: context, center: center, skyRadius: skyRadius, outerRadius: outerRadius)
        }
        return context.makeImage()
    }

    func drawConstellationLines(context: CGContext, mapRadius: Double, toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) {
        context.setStrokeColor(MapPalette.constellationLine)
        context.setLineWidth(max(0.6, mapRadius / 220.0))
        for path in catalog.constellationLines {
            var previous: (point: CGPoint, altitude: Double)? = nil
            for coordinate in path {
                let current = toCanvas(coordinate.rightAscension, coordinate.declination)
                if let previous = previous, previous.altitude > -5 || current.altitude > -5 {
                    context.move(to: previous.point)
                    context.addLine(to: current.point)
                }
                previous = current
            }
        }
        context.strokePath()
    }

    // Small maps skip constellation names so the text stays readable.
    func drawConstellationNames(context: CGContext, mapRadius: Double, labels: inout LabelPlacer, toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) {
        if mapRadius < 250 {
            return
        }
        let size = CGFloat(max(6.0, mapRadius / 26.0))
        for label in catalog.constellationLabels {
            let spot = toCanvas(label.rightAscension, label.declination)
            if spot.altitude < 8 {
                continue
            }
            _ = labels.place(label.name.uppercased(), at: spot.point, size: size, color: MapPalette.constellationName, centered: true, in: context)
        }
    }

    // Draws the star dots and returns the named ones, so their labels can go on after the planets'.
    func drawStars(context: CGContext, mapRadius: Double, toCanvas: (Double, Double) -> (point: CGPoint, altitude: Double)) -> [(name: String, point: CGPoint, radius: Double)] {
        var namedStars: [(name: String, point: CGPoint, radius: Double)] = []
        for star in catalog.stars {
            let spot = toCanvas(star.rightAscension, star.declination)
            if spot.altitude < 0 {
                continue
            }
            let radius = StarStyle.dotRadius(magnitude: star.magnitude, mapRadius: mapRadius)
            let color = StarStyle.color(colorIndex: star.colorIndex, magnitude: star.magnitude)
            StarGlow.draw(at: spot.point, coreRadius: radius, color: color, magnitude: star.magnitude, in: context)

            if !star.name.isEmpty {
                namedStars.append((star.name, spot.point, radius))
            }
        }
        return namedStars
    }

    func drawStarNames(_ namedStars: [(name: String, point: CGPoint, radius: Double)], context: CGContext, center: CGPoint, mapRadius: Double, labels: inout LabelPlacer) {
        let labelSize = CGFloat(mapRadius < 250 ? mapRadius / 9.0 : mapRadius / 17.0)
        for named in namedStars {
            labels.placeBeside(named.name, dot: named.point, dotRadius: named.radius, size: labelSize, color: MapPalette.starName,
                               mapCenter: center, mapRadius: mapRadius, in: context)
        }
    }

    // Compass letters sit on the dark ground ring, like the horizon markers in a planetarium app.
    func drawDirections(context: CGContext, center: CGPoint, skyRadius: Double, outerRadius: Double) {
        let gap = (skyRadius + outerRadius) / 2.0
        let size = CGFloat(max(8.0, (outerRadius - skyRadius) * 0.6))
        let letters: [(String, Double, Double)] = [("N", 0, 1), ("S", 0, -1), ("E", -1, 0), ("W", 1, 0)]
        for (letter, xSign, ySign) in letters {
            let point = CGPoint(x: center.x + xSign * gap, y: center.y + ySign * gap)
            MapText.draw(letter, at: point, size: size, color: MapPalette.compass, centered: true, in: context)
        }
    }
}
