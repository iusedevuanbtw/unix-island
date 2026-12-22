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
                            .frame(width: 50, height: 50)
                            .blur(radius: 10)
                        MascotView(mood: s.mood, size: 44, customImageData: s.customImageData, theme: s.theme)
                    }
                    .padding(.leading, 4)
                    .padding(.top, 2)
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
                    .padding(.top, 2)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 1.5) {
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

                        case .fastfetch:
                            Text("\(s.osName) [\(s.initName)/\(s.mood.pkgManager)]")
                                .font(.caption2.monospaced())
                                .foregroundStyle(txt)
                                .lineLimit(1)

                        case .uname:
                            Text("Darwin \(s.osName) 24.0 arm64")
                                .font(.caption2.monospaced())
                                .foregroundStyle(txt)
                                .lineLimit(1)
                        }

                        if let pc = s.pcLine, !pc.isEmpty {
                            Text(pc)
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                        }
                        if !s.statusText.isEmpty {
                            Text("$ \(s.statusText)")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(txt.opacity(0.92))
                                .lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 4) {
                        HStack(spacing: 6) {
                            Button(intent: CycleMoodIntent(direction: -1)) {
                                Image(systemName: "chevron.left")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 20)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            NeofetchColorBar(theme: s.theme, accent: accent, blockWidth: 9, blockHeight: 5)

                            Button(intent: ToggleExpandIntent()) {
                                Image(systemName: expanded ? "chevron.up" : "chevron.down")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 20)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: RefreshPCStatsIntent()) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 20)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: CycleMoodIntent(direction: 1)) {
                                Image(systemName: "chevron.right")
                                    .font(.caption2.bold())
                                    .foregroundStyle(accent)
                                    .frame(width: 24, height: 20)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        if expanded {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 10) {
                                    HStack(spacing: 3) {
                                        Text("cpu:").foregroundStyle(accent)
                                        Text(hw.cpu).foregroundStyle(txt)
                                    }
                                    Spacer(minLength: 4)
                                    HStack(spacing: 3) {
                                        Text("gpu:").foregroundStyle(accent)
                                        Text(hw.gpu).foregroundStyle(txt)
                                    }
                                }
                                HStack(spacing: 10) {
                                    HStack(spacing: 3) {
                                        Text("dev:").foregroundStyle(accent)
                                        Text(hw.model).foregroundStyle(txt.opacity(0.9))
                                    }
                                    Spacer(minLength: 4)
                                    HStack(spacing: 3) {
                                        Text("scr:").foregroundStyle(accent)
                                        Text(PhoneStats.screenInfo()).foregroundStyle(txt.opacity(0.85))
                                    }
                                }
                                HStack(spacing: 10) {
                                    HStack(spacing: 3) {
                                        Text("dsk:").foregroundStyle(accent)
                                        Text(PhoneStats.storageUsage()).foregroundStyle(txt.opacity(0.85))
                                    }
                                    Spacer(minLength: 4)
                                    HStack(spacing: 3) {
                                        Text("up:").foregroundStyle(accent)
                                        Text(s.pcURL ?? PhoneStats.uptimeShort()).foregroundStyle(txt.opacity(0.85))
                                    }
                                }
                            }
                            .font(.system(size: 9.5, design: .monospaced))
                            .lineLimit(1)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.top, 1)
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
