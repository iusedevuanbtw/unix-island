import ActivityKit
import SwiftUI
import WidgetKit

struct IslandWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            // Экран блокировки / баннер
            HStack(spacing: 12) {
                TuxPixelView(mood: context.state.mood, size: 42)
                    .padding(4)
                    .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 2) {
                    Text(context.attributes.petName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(context.state.statusText)
                        .font(.subheadline.monospaced())
                        .foregroundStyle(context.state.mood.tintColor)
                }

                Spacer()

                Image(systemName: context.state.mood.sfSymbol)
                    .font(.title3)
                    .foregroundStyle(context.state.mood.tintColor)
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.9))
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    TuxPixelView(mood: context.state.mood, size: 48)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: context.state.mood.sfSymbol)
                        .font(.title2)
                        .foregroundStyle(context.state.mood.tintColor)
                        .padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.attributes.petName)
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        Text(context.state.statusText)
                            .font(.callout.monospaced().bold())
                            .foregroundStyle(context.state.mood.tintColor)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("mode: \(context.state.mood.rawValue)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.gray)
                }
            } compactLeading: {
                TuxPixelView(mood: context.state.mood, size: 22)
                    .padding(.leading, 2)
            } compactTrailing: {
                Image(systemName: context.state.mood.sfSymbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(context.state.mood.tintColor)
                    .padding(.trailing, 2)
            } minimal: {
                TuxPixelView(mood: context.state.mood, size: 18, faceOnly: true)
            }
            .keylineTint(context.state.mood.tintColor)
        }
    }
}
