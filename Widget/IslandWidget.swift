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
    var blockWidth: CGFloat = 10
    var blockHeight: CGFloat = 5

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
                    Text(s.pcLine ?? s.osName)
                        .font(.caption2.monospaced().bold())
                        .foregroundStyle(txt)
                        .lineLimit(1)
                    if !s.statusText.isEmpty {
                        Text("$ \(s.statusText)")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(accent)
                            .lineLimit(1)
                    }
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
            let expanded = s.isExpanded ?? false
            let hw = PhoneStats.specs()

            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(0.32))
                            .frame(width: 44, height: 44)
                            .blur(radius: 8)
                        MascotView(mood: s.mood, size: 38, customImageData: s.customImageData, theme: s.theme)
                    }
                    .padding(.leading, 4)
                    .padding(.top, 2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(s.mood.shortTag)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(accent.opacity(0.22), in: Capsule())
                            .foregroundStyle(accent)

                        Text(s.startedAt, style: .timer)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.trailing)

                        Text("\(s.batteryPercent)%")
                            .font(.system(size: 9.5, design: .monospaced))
                            .foregroundStyle(accent.opacity(0.85))
                    }
                    .padding(.trailing, 4)
                    .padding(.top, 2)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(s.userHost)
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(accent)
                            .lineLimit(1)

                        switch s.mode {
                        case .neofetch:
                            Text("os:\(s.osName) • init:\(s.initName)")
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(txt)
                                .lineLimit(1)
                        case .fastfetch:
                            Text("\(s.osName) [\(s.initName)/\(s.mood.pkgManager)]")
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(txt)
                                .lineLimit(1)
                        case .uname:
                            Text("Darwin \(s.osName) 24.0 arm64")
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(txt)
                                .lineLimit(1)
                        }

                        if let pc = s.pcLine, !pc.isEmpty {
                            Text(pc)
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                        }
                        if !s.statusText.isEmpty {
                            Text("$ \(s.statusText)")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(txt.opacity(0.92))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 3) {
                        HStack(spacing: 5) {
                            Button(intent: CycleMoodIntent(direction: -1)) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 18)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            NeofetchColorBar(theme: s.theme, accent: accent, blockWidth: 8, blockHeight: 4.5)

                            Button(intent: ToggleExpandIntent()) {
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(accent)
                                    .rotationEffect(.degrees(expanded ? 180 : 0))
                                    .animation(.spring(response: 0.34, dampingFraction: 0.8), value: expanded)
                                    .frame(width: 24, height: 18)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: RefreshPCStatsIntent()) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 18)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: CycleMoodIntent(direction: 1)) {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 18)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        ZStack {
                            if expanded {
                                VStack(alignment: .leading, spacing: 1.5) {
                                    HStack {
                                        Text("cpu:\(hw.cpu)").foregroundStyle(txt)
                                        Spacer(minLength: 4)
                                        Text("gpu:\(hw.gpu)").foregroundStyle(txt)
                                    }
                                    HStack {
                                        Text(hw.model).foregroundStyle(txt.opacity(0.9))
                                        Spacer(minLength: 4)
                                        Text("dsk:\(PhoneStats.storageUsage())").foregroundStyle(accent)
                                        Text("up:\(s.pcURL ?? PhoneStats.uptimeShort())").foregroundStyle(txt.opacity(0.85))
                                    }
                                }
                                .font(.system(size: 8.5, design: .monospaced))
                                .lineLimit(1)
                            } else {
                                HStack(spacing: 8) {
                                    Text(hw.model).foregroundStyle(txt.opacity(0.75))
                                    Text("•").foregroundStyle(accent.opacity(0.6))
                                    Text("dsk:\(PhoneStats.storageUsage())").foregroundStyle(accent.opacity(0.9))
                                    Text("•").foregroundStyle(accent.opacity(0.6))
                                    Text("нажми ⌄").foregroundStyle(txt.opacity(0.45))
                                }
                                .font(.system(size: 8.5, design: .monospaced))
                                .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
                        .padding(.horizontal, 8)
                        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 7))
                    }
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
