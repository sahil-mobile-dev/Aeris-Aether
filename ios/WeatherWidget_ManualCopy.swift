import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), imagePath: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), imagePath: nil)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let userDefaults = UserDefaults(suiteName: "group.aeris_aether")
        let imagePath = userDefaults?.string(forKey: "widget_image_path")
        
        let entry = SimpleEntry(date: Date(), imagePath: imagePath)

        // Refresh every hour or so, though the app will trigger reloads.
        let nextUpdateDate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdateDate))
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let imagePath: String?
}

struct WeatherWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        if let path = entry.imagePath,
           let uiImage = UIImage(contentsOfFile: path) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            // Fallback view if no image is rendered yet
            VStack {
                Text("Open App")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .containerBackground(for: .widget) {
                 Color.black
            }
        }
    }
}

@main
struct WeatherWidget: Widget {
    let kind: String = "WeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            WeatherWidgetEntryView(entry: entry)
                .containerBackground(for: .widget) {
                    // Match the widget background or use clear if the image fills it
                    Color(red: 0.18, green: 0.14, blue: 0.18) // #2E232F approx
                }
        }
        .configurationDisplayName("Weather Widget")
        .description("Shows current weather and forecast.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled() // Important for full bleed image
    }
}

extension WidgetConfiguration {
    func contentMarginsDisabled() -> some WidgetConfiguration {
        if #available(iOSApplicationExtension 17.0, *) {
            return self.contentMarginsDisabled()
        } else {
            return self
        }
    }
}
