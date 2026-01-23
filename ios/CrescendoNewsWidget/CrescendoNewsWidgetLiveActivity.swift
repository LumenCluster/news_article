//
//  CrescendoNewsWidgetLiveActivity.swift
//  CrescendoNewsWidget
//
//  Created by Farwah Mehmood on 1/23/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct CrescendoNewsWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct CrescendoNewsWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CrescendoNewsWidgetAttributes.self) { context in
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

extension CrescendoNewsWidgetAttributes {
    fileprivate static var preview: CrescendoNewsWidgetAttributes {
        CrescendoNewsWidgetAttributes(name: "World")
    }
}

extension CrescendoNewsWidgetAttributes.ContentState {
    fileprivate static var smiley: CrescendoNewsWidgetAttributes.ContentState {
        CrescendoNewsWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: CrescendoNewsWidgetAttributes.ContentState {
         CrescendoNewsWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: CrescendoNewsWidgetAttributes.preview) {
   CrescendoNewsWidgetLiveActivity()
} contentStates: {
    CrescendoNewsWidgetAttributes.ContentState.smiley
    CrescendoNewsWidgetAttributes.ContentState.starEyes
}
