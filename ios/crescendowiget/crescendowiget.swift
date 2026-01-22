import WidgetKit
import SwiftUI

// MARK: - Entry
struct SimpleEntry: TimelineEntry {
    let date: Date
}

// MARK: - Provider
struct CrescendoProvider: TimelineProvider {

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        completion(SimpleEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let currentDate = Date()
        let entry = SimpleEntry(date: currentDate)

        // refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: currentDate)!

        completion(
            Timeline(entries: [entry], policy: .after(nextUpdate))
        )
    }
}

// MARK: - View
import WidgetKit
import SwiftUI

struct WidgetView: View {
    let entry: SimpleEntry

    var body: some View {
        VStack(spacing: 8) {
            Text(entry.date, style: .date)
                .font(.headline)

            Text(entry.date, style: .time)
                .font(.title)

            Text("NYC")
                .font(.subheadline)
        }
        .padding()
.background(Color.black.opacity(0.1))
    }
}

// MARK: - Widget
struct crescendowiget: Widget {

    let kind = "com.news.updates.crescendo.crescendowiget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CrescendoProvider()) { entry in
            WidgetView(entry: entry)
        }
        .configurationDisplayName("Crescendo News")
        .description("Shows date and time.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}






