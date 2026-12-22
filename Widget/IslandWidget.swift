import ActivityKit
import SwiftUI
import WidgetKit

private let neofetchPalette: [Color] = [
    Color(white: 0.24),
    Color(red: 0.88, green: 0.25, blue: 0.25),
    Color(red: 0.30, green: 0.72, blue: 0.40),
    Color(red: 0.94, green: 0.78, blue: 0.24),
    Color(red: 0.28, green: 0.56, blue: 0.90),
    Color(red: 0.72, green: 0.42, blue: 0.88),
    Color(red: 0.24, green: 0.76, blue: 0.82),
    Color(white: 0.90)
]

private struct NeofetchColorBar: View {
    var blockWidth: CGFloat = 12
    var blockHeight: CGFloat = 6

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<neofetchPalette.count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(neofetchPalette[i])
                    .frame(width: blockWidth, height: blockHeight)
            }
        }
    }
}

struct IslandWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(context.state.mood.tintColor.opacity(0.32))
                        .frame(width: 50, height: 50)
                        .blur(radius: 10)
                    TuxPixelView(mood: context.state.mood, size: 42)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("yardg@iphone")
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(context.state.mood.tintColor)
                    Text(context.state.statusText)
                        .font(.subheadline.monospaced().bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    NeofetchColorBar(blockWidth: 10, blockHeight: 5)
                        .padding(.top, 2)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(context.state.mood.initSystem)
                        .font(.caption2.monospaced())
                        .foregroundStyle(.gray)
                    Text(context.state.startedAt, style: .timer)
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.92))
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ZStack {
                        Circle()
                            .fill(context.state.mood.tintColor.opacity(0.32))
                            .frame(width: 54, height: 54)
                            .blur(radius: 10)
                        TuxPixelView(mood: context.state.mood, size: 48)
                    }
                    .padding(.leading, 4)
                    .padding(.top, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(context.state.mood.shortTag)
                            .font(.caption2.monospaced().bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                context.state.mood.tintColor.opacity(0.22),
                                in: Capsule()
                            )
                            .foregroundStyle(context.state.mood.tintColor)

                        Text(context.state.startedAt, style: .timer)
                            .font(.caption2.monospaced())
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.trailing, 4)
                    .padding(.top, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("yardg@iphone")
                            .font(.caption.monospaced().bold())
                            .foregroundStyle(context.state.mood.tintColor)
                        HStack(spacing: 4) {
                            Text("os:").foregroundStyle(context.state.mood.tintColor)
                            Text(context.state.statusText)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        .font(.caption2.monospaced())
                        HStack(spacing: 4) {
                            Text("init:").foregroundStyle(context.state.mood.tintColor)
                            Text(context.state.mood.initSystem).foregroundStyle(.white.opacity(0.85))
                            Text("•").foregroundStyle(.gray)
                            Text("pkg:").foregroundStyle(context.state.mood.tintColor)
                            Text(context.state.mood.pkgManager).foregroundStyle(.white.opacity(0.85))
                        }
                        .font(.caption2.monospaced())
                        .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    NeofetchColorBar(blockWidth: 16, blockHeight: 6)
                        .padding(.top, 2)
                }
            } compactLeading: {
                ZStack {
                    Circle()
                        .fill(context.state.mood.tintColor.opacity(0.28))
                        .frame(width: 24, height: 24)
                        .blur(radius: 4)
                    TuxPixelView(mood: context.state.mood, size: 22)
                }
                .padding(.leading, 2)
            } compactTrailing: {
                Text(context.state.mood.shortTag)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(context.state.mood.tintColor)
                    .padding(.trailing, 3)
            } minimal: {
                TuxPixelView(mood: context.state.mood, size: 18)
            }
            .keylineTint(context.state.mood.tintColor)
        }
    }
}
