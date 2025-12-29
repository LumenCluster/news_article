//
//  HomeWidget.swift
//  HomeWidget
//
//  Created by Farwah Mehmood on 12/24/25.
//

import WidgetKit
import SwiftUI

// MARK: - Timeline Provider
struct Provider: TimelineProvider {

    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            title: "Loading trending news…",
            author: ""
        )
    }

    func getSnapshot(
    in context: Context,
    completion: @escaping (SimpleEntry) -> Void
    ) {
        completion(loadEntry())
    }

    func getTimeline(
    in context: Context,
    completion: @escaping (Timeline<SimpleEntry>) -> Void
    ) {
        let entry = loadEntry()

        let timeline = Timeline(
            entries: [entry],
            policy: .atEnd
        )

        completion(timeline)
    }

    // 🔹 READ DATA FROM FLUTTER (App Group)
    private func loadEntry() -> SimpleEntry {
        let defaults = UserDefaults(
            suiteName: "group.com.lumencluster.crescendo"
        )

        let title =
        defaults?.string(forKey: "widget_title")
        ?? "Hello Crescendo 👋"

        let author =
        defaults?.string(forKey: "widget_author")
        ?? ""

        return SimpleEntry(
            date: Date(),
            title: title,
            author: author
        )
    }
}

// MARK: - Entry Model
struct SimpleEntry: TimelineEntry {
    let date: Date
    let title: String
    let author: String
}

// MARK: - Widget UI
struct HomeWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {

            Text(entry.title)
            .font(.headline)
            .lineLimit(3)

            if !entry.author.isEmpty {
                Text("By \(entry.author)")
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget Definition
@main
struct HomeWidget: Widget {
    let kind: String = "HomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: kind,
            provider: Provider()
        ) { entry in
            HomeWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Cresendo News")
        .description("Shows latest trending news")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview
#Preview(as: .systemSmall) {
    HomeWidget()
} timeline: {
    SimpleEntry(
        date: .now,
        title: "Breaking: Widgets Now Show Trending News 🚀",
        author: "Cresendo News"
    )
}









////
////  HomeWidget.swift
////  HomeWidget
////
////  Created by Farwah Mehmood on 12/24/25.
////
//
//import WidgetKit
//import SwiftUI
//
//struct Provider: AppIntentTimelineProvider {
//    func placeholder(in context: Context) -> SimpleEntry {
//        SimpleEntry(date: Date(), configuration: ConfigurationAppIntent())
//    }
//
//    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> SimpleEntry {
//        SimpleEntry(date: Date(), configuration: configuration)
//    }
//
//    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<SimpleEntry> {
//        var entries: [SimpleEntry] = []
//
//        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
//        let currentDate = Date()
//        for hourOffset in 0 ..< 5 {
//            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
//            let entry = SimpleEntry(date: entryDate, configuration: configuration)
//            entries.append(entry)
//        }
//
//        return Timeline(entries: entries, policy: .atEnd)
//    }
//
////    func relevances() async -> WidgetRelevances<ConfigurationAppIntent> {
////        // Generate a list containing the contexts this widget is relevant in.
////    }
//}
//
//struct SimpleEntry: TimelineEntry {
//    let date: Date
//    let configuration: ConfigurationAppIntent
//}
//
//struct HomeWidgetEntryView : View {
//    var entry: Provider.Entry
//
//    var body: some View {
//        VStack {
//            Text("Time:")
//            Text(entry.date, style: .time)
//
//            Text("Favorite Emoji:")
//            Text(entry.configuration.favoriteEmoji)
//        }
//    }
//}
//
//struct HomeWidget: Widget {
//    let kind: String = "HomeWidget"
//
//    var body: some WidgetConfiguration {
//        AppIntentConfiguration(kind: kind, intent: ConfigurationAppIntent.self, provider: Provider()) { entry in
//            HomeWidgetEntryView(entry: entry)
//                .containerBackground(.fill.tertiary, for: .widget)
//        }
//    }
//}
//
//extension ConfigurationAppIntent {
//    fileprivate static var smiley: ConfigurationAppIntent {
//        let intent = ConfigurationAppIntent()
//        intent.favoriteEmoji = "😀"
//        return intent
//    }
//
//    fileprivate static var starEyes: ConfigurationAppIntent {
//        let intent = ConfigurationAppIntent()
//        intent.favoriteEmoji = "🤩"
//        return intent
//    }
//}
//
//#Preview(as: .systemSmall) {
//    HomeWidget()
//} timeline: {
//    SimpleEntry(date: .now, configuration: .smiley)
//    SimpleEntry(date: .now, configuration: .starEyes)
//}
