import ActivityKit
import AppIntents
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
    let theme: TerminalTheme
    let accent: Color
    var blockWidth: CGFloat = 12
    var blockHeight: CGFloat = 6

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<neofetchPalette.count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(theme == .native ? neofetchPalette[i] : accent.opacity(0.25 + Double(i) * 0.09))
                    .frame(width: blockWidth, height: blockHeight)
            }
        }
    }
}

struct IslandWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: IslandAttributes.self) { context in
            let s = context.state
            let accent = s.theme.accent(for: s.mood)
            let txt = s.theme.textColor()

            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.32))
                        .frame(width: 48, height: 48)
                        .blur(radius: 10)
                    MascotView(mood: s.mood, size: 42, customImageData: s.customImageData, theme: s.theme)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(s.userHost)
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(accent)
                    Text(s.statusText.isEmpty ? s.osName : "$ \(s.statusText)")
                        .font(.subheadline.monospaced().bold())
                        .foregroundStyle(txt)
                        .lineLimit(1)
                    NeofetchColorBar(theme: s.theme, accent: accent, blockWidth: 10, blockHeight: 5)
                        .padding(.top, 2)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("bat: \(s.batteryPercent)%")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.gray)
                    Text(s.startedAt, style: .timer)
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(txt.opacity(0.9))
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding()
            .activityBackgroundTint(Color.black.opacity(0.94))
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            let s = context.state
            let accent = s.theme.accent(for: s.mood)
            let txt = s.theme.textColor()

            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(0.32))
                            .frame(width: 54, height: 54)
                            .blur(radius: 10)
                        MascotView(mood: s.mood, size: 48, customImageData: s.customImageData, theme: s.theme)
                    }
                    .padding(.leading, 4)
                    .padding(.top, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(s.mood.shortTag)
                            .font(.caption2.monospaced().bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(accent.opacity(0.22), in: Capsule())
                            .foregroundStyle(accent)

                        Text(s.startedAt, style: .timer)
                            .font(.caption2.monospaced())
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.trailing)

                        Text("\(s.batteryPercent)%")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(accent.opacity(0.85))
                    }
                    .padding(.trailing, 4)
                    .padding(.top, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.userHost)
                            .font(.caption.monospaced().bold())
                            .foregroundStyle(accent)
                            .lineLimit(1)

                        switch s.mode {
                        case .neofetch:
                            HStack(spacing: 4) {
                                Text("os:").foregroundStyle(accent)
                                Text(s.osName).foregroundStyle(txt).lineLimit(1)
                            }
                            .font(.caption2.monospaced())
                            HStack(spacing: 4) {
                                Text("init:").foregroundStyle(accent)
                                Text(s.initName).foregroundStyle(txt.opacity(0.85))
                                Text("•").foregroundStyle(.gray)
                                Text("pkg:").foregroundStyle(accent)
                                Text(s.mood.pkgManager).foregroundStyle(txt.opacity(0.85))
                            }
                            .font(.caption2.monospaced())
                            .lineLimit(1)
                            if !s.statusText.isEmpty {
                                Text("$ \(s.statusText)")
                                    .font(.caption2.monospaced().bold())
                                    .foregroundStyle(accent.opacity(0.95))
                                    .lineLimit(1)
                            }

                        case .fastfetch:
                            Text("\(s.osName) [\(s.initName)/\(s.mood.pkgManager)]")
                                .font(.caption2.monospaced())
                                .foregroundStyle(txt)
                                .lineLimit(1)
                            if !s.statusText.isEmpty {
                                Text("$ \(s.statusText)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(txt.opacity(0.85))
                                    .lineLimit(1)
                            }

                        case .uname:
                            Text("Darwin \(s.osName) 24.0 arm64")
                                .font(.caption2.monospaced())
                                .foregroundStyle(txt)
                                .lineLimit(1)
                            Text(s.statusText.isEmpty ? "bat:\(s.batteryPercent)%" : "$ \(s.statusText) • bat:\(s.batteryPercent)%")
                                .font(.caption2.monospaced())
                                .foregroundStyle(txt.opacity(0.85))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 12) {
                        Button(intent: CycleMoodIntent(direction: -1)) {
                            Image(systemName: "chevron.left")
                                .font(.caption.bold())
                                .foregroundStyle(accent)
                                .frame(width: 28, height: 22)
                                .background(accent.opacity(0.18), in: Capsule())
                        }
                        .buttonStyle(.plain)

                        NeofetchColorBar(theme: s.theme, accent: accent, blockWidth: 14, blockHeight: 6)

                        Button(intent: CycleMoodIntent(direction: 1)) {
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(accent)
                                .frame(width: 28, height: 22)
                                .background(accent.opacity(0.18), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 2)
                }
            } compactLeading: {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.28))
                        .frame(width: 24, height: 24)
                        .blur(radius: 4)
                    MascotView(mood: s.mood, size: 22, customImageData: s.customImageData, theme: s.theme)
                }
                .padding(.leading, 2)
            } compactTrailing: {
                Text(s.mood.shortTag)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(accent)
                    .padding(.trailing, 3)
            } minimal: {
                MascotView(mood: s.mood, size: 18, customImageData: s.customImageData, theme: s.theme)
            }
            .keylineTint(accent)
        }
    }
}
