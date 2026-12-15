// Registers the Star Map widget with macOS and lists the sizes it comes in.
import SwiftUI
import WidgetKit

@main
struct StarMapWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "StarMapWidget", provider: StarMapTimelineProvider()) { entry in
            StarMapWidgetView(entry: entry)
        }
        .configurationDisplayName("Star Map")
        .description("Tonight's sky with the Moon and planets, plus sunset and moon times.")
        .containerBackgroundRemovable(false)
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge])
    }
}
