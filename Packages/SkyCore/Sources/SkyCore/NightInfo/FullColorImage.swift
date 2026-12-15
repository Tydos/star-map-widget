// Asks macOS to keep a widget picture in full color instead of tinting or graying it.
import SwiftUI
import WidgetKit

extension Image {
    @ViewBuilder
    public func keepFullColor() -> some View {
        if #available(macOS 15.0, *) {
            self.widgetAccentedRenderingMode(.fullColor)
        } else {
            self
        }
    }
}
