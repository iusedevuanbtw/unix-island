import ActivityKit
import WidgetKit
import SwiftUI

@main
struct IslandWidgetBundle: WidgetBundle {
    var body: some Widget {
        IslandLiveActivity()
    }
}

struct IslandLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            HStack {
                Image(systemName: context.state.iconName)
                    .font(.title2)
                Text(context.state.label)
                    .font(.headline)
                Spacer()
            }
            .padding()
            .activityBackgroundTint(.black.opacity(0.8))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: context.state.iconName)
                        .font(.title2)
                        .foregroundColor(.cyan)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.label)
                        .font(.headline)
                        .foregroundColor(.white)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Живёт в островке")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            } compactLeading: {
                Image(systemName: context.state.iconName)
                    .foregroundColor(.cyan)
            } compactTrailing: {
                Text(context.state.label)
                    .font(.caption2)
                    .foregroundColor(.white)
            } minimal: {
                Image(systemName: context.state.iconName)
                    .foregroundColor(.cyan)
            }
        }
    }
}
