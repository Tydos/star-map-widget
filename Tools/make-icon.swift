// Draws the Star Map app logo (a crescent moon and stars on a night-sky tile) and saves it as a 1024 pixel PNG.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024.0
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!

func color(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    return CGColor(red: r, green: g, blue: b, alpha: a)
}

// Tile: Apple's icon grid uses an 824 pixel rounded square centered in 1024.
let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
let tilePath = CGPath(roundedRect: tile, cornerWidth: 185, cornerHeight: 185, transform: nil)
context.saveGState()
context.addPath(tilePath)
context.clip()
let sky = CGGradient(colorsSpace: space, colors: [color(0.10, 0.17, 0.36), color(0.02, 0.03, 0.10)] as CFArray, locations: [0, 1])!
context.drawLinearGradient(sky, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])

// Faint ring like the star map's horizon, with a dashed sun path across it.
context.setStrokeColor(color(0.35, 0.55, 0.60, 0.55))
context.setLineWidth(6)
context.strokeEllipse(in: CGRect(x: 190, y: 190, width: 644, height: 644))
context.setStrokeColor(color(0.85, 0.70, 0.35, 0.45))
context.setLineWidth(5)
context.setLineDash(phase: 0, lengths: [26, 18])
context.move(to: CGPoint(x: 200, y: 400))
context.addQuadCurve(to: CGPoint(x: 824, y: 560), control: CGPoint(x: 520, y: 700))
context.strokePath()
context.setLineDash(phase: 0, lengths: [])

// A small constellation: blue lines joining bright stars.
let stars: [(Double, Double, Double)] = [(300, 690, 16), (390, 600, 11), (470, 650, 13), (560, 560, 10), (650, 720, 18), (360, 310, 9), (700, 330, 12)]
context.setStrokeColor(color(0.30, 0.55, 0.95, 0.75))
context.setLineWidth(5)
context.move(to: CGPoint(x: stars[0].0, y: stars[0].1))
for index in 1...4 {
    context.addLine(to: CGPoint(x: stars[index].0, y: stars[index].1))
}
context.strokePath()
for (x, y, r) in stars {
    let glow = CGGradient(colorsSpace: space, colors: [color(0.85, 0.90, 1.0, 0.55), color(0.85, 0.90, 1.0, 0)] as CFArray, locations: [0, 1])!
    context.drawRadialGradient(glow, startCenter: CGPoint(x: x, y: y), startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: r * 3, options: [])
    context.setFillColor(color(0.95, 0.97, 1.0))
    context.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
}

// Crescent moon: a cream disk with a sky-colored disk cut out of it.
let moonCenter = CGPoint(x: 560, y: 400)
let moonRadius = 150.0
let moonGlow = CGGradient(colorsSpace: space, colors: [color(1.0, 0.92, 0.70, 0.35), color(1.0, 0.92, 0.70, 0)] as CFArray, locations: [0, 1])!
context.drawRadialGradient(moonGlow, startCenter: moonCenter, startRadius: moonRadius * 0.8, endCenter: moonCenter, endRadius: moonRadius * 1.6, options: [])
context.beginTransparencyLayer(auxiliaryInfo: nil)
context.setFillColor(color(1.0, 0.93, 0.74))
context.fillEllipse(in: CGRect(x: moonCenter.x - moonRadius, y: moonCenter.y - moonRadius, width: moonRadius * 2, height: moonRadius * 2))
context.setBlendMode(.clear)
context.fillEllipse(in: CGRect(x: moonCenter.x - moonRadius + 70, y: moonCenter.y - moonRadius + 45, width: moonRadius * 2, height: moonRadius * 2))
context.setBlendMode(.normal)
context.endTransparencyLayer()
context.restoreGState()

let output = URL(fileURLWithPath: CommandLine.arguments[1])
let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
CGImageDestinationFinalize(destination)
