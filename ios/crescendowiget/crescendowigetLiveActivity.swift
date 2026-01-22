//
//  crescendowigetLiveActivity.swift
//  crescendowiget
//
//  Created by Farwah Mehmood on 1/21/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct crescendowigetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct crescendowigetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: crescendowigetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension crescendowigetAttributes {
    fileprivate static var preview: crescendowigetAttributes {
        crescendowigetAttributes(name: "World")
    }
}

extension crescendowigetAttributes.ContentState {
    fileprivate static var smiley: crescendowigetAttributes.ContentState {
        crescendowigetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: crescendowigetAttributes.ContentState {
         crescendowigetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: crescendowigetAttributes.preview) {
   crescendowigetLiveActivity()
} contentStates: {
    crescendowigetAttributes.ContentState.smiley
    crescendowigetAttributes.ContentState.starEyes
}
