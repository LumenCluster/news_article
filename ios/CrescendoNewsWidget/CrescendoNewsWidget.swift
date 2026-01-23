import WidgetKit
import SwiftUI

struct NewsEntry: TimelineEntry {
    let date: Date
    let headline: String
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> NewsEntry {
        NewsEntry(date: Date(), headline: "Loading...")
    }

    func getSnapshot(in context: Context, completion: @escaping (NewsEntry) -> ()) {
        let entry = NewsEntry(date: Date(), headline: loadHeadline())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NewsEntry>) -> ()) {
        let entry = NewsEntry(date: Date(), headline: loadHeadline())
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(60)))
        completion(timeline)
    }

    private func loadHeadline() -> String {
        let defaults = UserDefaults(suiteName: "group.com.news.crescendowidget")
        return defaults?.string(forKey: "headline") ?? "No news yet"
    }
}

struct CrescendoNewsWidgetEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        ZStack {
            Color.purple
            VStack {
                Text("Crescendo News")
                    .font(.headline)
                    .foregroundColor(.white)
                Text(entry.headline)
                    .font(.body)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}



struct CrescendoNewsWidget: Widget {
    let kind: String = "CrescendoNewsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            CrescendoNewsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Crescendo News")
        .description("Shows the latest headline from the app.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
