// Text colors for the night list: night-sky colors normally, system colors when macOS fades or tints the widget.
import SwiftUI
import WidgetKit

public struct NightPalette {
    public let text: Color
    public let bright: Color
    public let accent: Color
    public let muted: Color
    public let chipBackground: Color

    // Light text made for the dark night-sky background.
    public static let night = NightPalette(
        text: Color(red: 0.82, green: 0.86, blue: 0.95),
        bright: Color(red: 0.95, green: 0.97, blue: 1.0),
        accent: Color(red: 0.95, green: 0.55, blue: 0.30),
        muted: Color(red: 0.70, green: 0.78, blue: 0.95),
        chipBackground: Color.white.opacity(0.06)
    )

    // System colors that turn dark on a light desktop and light on a dark one.
    public static let system = NightPalette(
        text: Color.secondary,
        bright: Color.primary,
        accent: Color.primary,
        muted: Color.secondary,
        chipBackground: Color.primary.opacity(0.08)
    )
}

private struct NightPaletteKey: EnvironmentKey {
    static let defaultValue = NightPalette.night
}

extension EnvironmentValues {
    public var nightPalette: NightPalette {
        get { self[NightPaletteKey.self] }
        set { self[NightPaletteKey.self] = newValue }
    }
}

// Picks the palette from how macOS is drawing the widget right now.
private struct AdaptiveNightPalette: ViewModifier {
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.showsWidgetContainerBackground) private var showsBackground

    func body(content: Content) -> some View {
        let useNightColors = renderingMode == .fullColor && showsBackground
        content.environment(\.nightPalette, useNightColors ? NightPalette.night : NightPalette.system)
    }
}

extension View {
    public func adaptiveNightPalette() -> some View {
        modifier(AdaptiveNightPalette())
    }
}
