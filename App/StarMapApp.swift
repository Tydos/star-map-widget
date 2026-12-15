// The small app that carries the widget, asks for location, and shows a big preview.
import SkyCore
import SwiftUI
import WidgetKit

@main
struct StarMapApp: App {
    var body: some Scene {
        WindowGroup("Star Map") {
            PreviewWindow()
        }
        .windowResizability(.contentSize)
    }
}

struct PreviewWindow: View {
    @StateObject private var permission = LocationPermission()

    var body: some View {
        VStack(spacing: 12) {
            let skyTime = NightSkyTime.timeToDraw(for: Date())
            if let image = StarMapRenderer().image(date: skyTime, location: permission.location, pixelSize: 800, caption: MapCaption.text(skyTime: skyTime, now: Date())) {
                Image(decorative: image, scale: 2)
            }
            NightSummaryView(summary: NightSummaryBuilder.make(skyTime: skyTime, location: permission.location), length: .long)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 0.02, green: 0.03, blue: 0.08), in: RoundedRectangle(cornerRadius: 10))
            Text(permission.statusText)
            Text("To add the widget: right-click the desktop, choose Edit Widgets, and search for Star Map.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(width: 460)
        .onAppear {
            permission.request()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
