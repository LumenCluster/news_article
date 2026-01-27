import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct NewsEntry: TimelineEntry {
    let date: Date
    let articles: [[String: Any]]
}

// MARK: - Provider
struct Provider: TimelineProvider {

    func placeholder(in context: Context) -> NewsEntry {
        NewsEntry(date: Date(), articles: sampleArticles())
    }

    func getSnapshot(in context: Context, completion: @escaping (NewsEntry) -> ()) {
        completion(
            NewsEntry(
                date: Date(),
                articles: loadArticles()
            )
        )
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NewsEntry>) -> ()) {
        let entry = NewsEntry(
            date: Date(),
            articles: loadArticles()
        )

        // Refresh every 5 minutes (Apple-safe)
        let timeline = Timeline(
            entries: [entry],
            policy: .after(Date().addingTimeInterval(300))
        )

        completion(timeline)
    }

    // MARK: - Load from App Group
    private func loadArticles() -> [[String: Any]] {
        let defaults = UserDefaults(suiteName: "group.com.news.crescendowidget")
        return defaults?.array(forKey: "trending_articles") as? [[String: Any]] ?? []
    }

    // MARK: - Placeholder data
    private func sampleArticles() -> [[String: Any]] {
        [
            ["title": "Top Trending News", "author": "Crescendo"],
            ["title": "Latest Updates from Around the World", "author": "Crescendo"]
        ]
    }
}

struct CrescendoNewsWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        ZStack {
            Color.black

            VStack(alignment: .leading, spacing: 6) {

                // Header
                HStack {
                    Text("Breaking News")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.red)

                    Spacer()

                    Text("CRESCENDO")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                }

                // Articles
                if entry.articles.isEmpty {

                    Text("No trending news")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)

                } else {

                    let topArticles = Array(entry.articles.prefix(2))

                    ForEach(topArticles.indices, id: \.self) { index in
                        let article = topArticles[index]

                        VStack(alignment: .leading, spacing: 2) {

                            Text(article["title"] as? String ?? "")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white)
                            .lineLimit(2)

                            if index != topArticles.count - 1 {
                                Divider()
                                .background(Color.white.opacity(0.2))
                            }
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(8)   // Reduced side spacing
        }
    }
}

// MARK: - Widget Configuration
struct CrescendoNewsWidget: Widget {
    let kind: String = "CrescendoNewsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            CrescendoNewsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Crescendo News")
        .description("Shows the top trending news articles.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
