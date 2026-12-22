import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Хранилище стейта виджета (без App Group, всё живёт в самом виджете)

private enum WidgetStore {
    private static let d = UserDefaults.standard
    private static let kMood = "unix_widget_mood"
    private static let kTheme = "unix_widget_theme"
    private static let kMode = "unix_widget_mode"
    private static let kExpanded = "unix_widget_expanded"
    private static let kHost = "unix_widget_host"

    static var mood: TuxMood {
        get { TuxMood(rawValue: d.string(forKey: kMood) ?? "") ?? .voidLinux }
        set { d.set(newValue.rawValue, forKey: kMood) }
    }

    static var theme: TerminalTheme {
        get { TerminalTheme(rawValue: d.string(forKey: kTheme) ?? "") ?? .native }
        set { d.set(newValue.rawValue, forKey: kTheme) }
    }

    static var mode: DisplayMode {
        get { DisplayMode(rawValue: d.string(forKey: kMode) ?? "") ?? .neofetch }
        set { d.set(newValue.rawValue, forKey: kMode) }
    }

    static var isExpanded: Bool {
        get { d.bool(forKey: kExpanded) }
        set { d.set(newValue, forKey: kExpanded) }
    }

    static var userHost: String {
        get { d.string(forKey: kHost) ?? "yardg@iphone" }
        set { d.set(newValue, forKey: kHost) }
    }

    static func reload() {
        WidgetCenter.shared.reloadTimelines(ofKind: "HomeNeofetchWidget")
    }
}

// MARK: - Интерактивные интенты виджета

struct WidgetCycleMoodIntent: AppIntent {
    static var title: LocalizedStringResource = "Сменить маскота на виджете"
    @Parameter(title: "Direction") var direction: Int

    init() { self.direction = 1 }
    init(direction: Int) { self.direction = direction }

    func perform() async throws -> some IntentResult {
        let all = TuxMood.allCases
        let cur = all.firstIndex(of: WidgetStore.mood) ?? 0
        let next = (cur + direction + all.count) % all.count
        WidgetStore.mood = all[next]
        WidgetStore.reload()
        return .result()
    }
}

struct WidgetCycleModeIntent: AppIntent {
    static var title: LocalizedStringResource = "Сменить режим вывода"
    init() {}

    func perform() async throws -> some IntentResult {
        let all = DisplayMode.allCases
        let cur = all.firstIndex(of: WidgetStore.mode) ?? 0
        WidgetStore.mode = all[(cur + 1) % all.count]
        WidgetStore.reload()
        return .result()
    }
}

struct WidgetCycleThemeIntent: AppIntent {
    static var title: LocalizedStringResource = "Сменить тему виджета"
    init() {}

    func perform() async throws -> some IntentResult {
        let all = TerminalTheme.allCases
        let cur = all.firstIndex(of: WidgetStore.theme) ?? 0
        WidgetStore.theme = all[(cur + 1) % all.count]
        WidgetStore.reload()
        return .result()
    }
}

struct WidgetToggleExpandIntent: AppIntent {
    static var title: LocalizedStringResource = "Показать/скрыть железо на виджете"
    init() {}

    func perform() async throws -> some IntentResult {
        WidgetStore.isExpanded.toggle()
        WidgetStore.reload()
        return .result()
    }
}

struct WidgetRefreshIntent: AppIntent {
    static var title: LocalizedStringResource = "Обновить стату на виджете"
    init() {}

    func perform() async throws -> some IntentResult {
        WidgetStore.reload()
        return .result()
    }
}

// MARK: - Timeline

struct NeofetchEntry: TimelineEntry {
    let date: Date
    let mood: TuxMood
    let theme: TerminalTheme
    let mode: DisplayMode
    let isExpanded: Bool
    let userHost: String
    let summary: String
    let uptime: String
    let storage: String
    let battery: Int
    let model: String
    let cpu: String
    let gpu: String
}

struct NeofetchProvider: TimelineProvider {
    func placeholder(in context: Context) -> NeofetchEntry { makeEntry() }

    func getSnapshot(in context: Context, completion: @escaping (NeofetchEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NeofetchEntry>) -> Void) {
        let entry = makeEntry()
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date().addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func makeEntry() -> NeofetchEntry {
        let hw = PhoneStats.specs()
        return NeofetchEntry(
            date: Date(),
            mood: WidgetStore.mood,
            theme: WidgetStore.theme,
            mode: WidgetStore.mode,
            isExpanded: WidgetStore.isExpanded,
            userHost: WidgetStore.userHost,
            summary: PhoneStats.summaryLine(),
            uptime: PhoneStats.uptimeShort(),
            storage: PhoneStats.storageUsage(),
            battery: PhoneStats.batteryPercent(),
            model: hw.model,
            cpu: hw.cpu,
            gpu: hw.gpu
        )
    }
}

// MARK: - UI

private let widgetPalette: [Color] = [
    Color(white: 0.24),
    Color(red: 0.88, green: 0.25, blue: 0.25),
    Color(red: 0.30, green: 0.72, blue: 0.40),
    Color(red: 0.94, green: 0.78, blue: 0.24),
    Color(red: 0.28, green: 0.56, blue: 0.90),
    Color(red: 0.72, green: 0.42, blue: 0.88),
    Color(red: 0.24, green: 0.76, blue: 0.82),
    Color(white: 0.88)
]

struct HomeNeofetchWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NeofetchEntry

    private var accent: Color { entry.theme.accent(for: entry.mood) }
    private var txt: Color { entry.theme.textColor() }

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1.5) {
                Text("\(entry.userHost) • \(entry.battery)%")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                if entry.mode == .uname {
                    Text("Darwin \(entry.mood.title) arm64 up:\(entry.uptime)")
                        .font(.system(size: 9, design: .monospaced))
                        .lineLimit(1)
                } else {
                    Text("\(entry.mood.buttonLabel) • \(entry.summary)")
                        .font(.system(size: 9, design: .monospaced))
                        .lineLimit(1)
                }
                Text("dsk:\(entry.storage) up:\(entry.uptime)")
                    .font(.system(size: 8.5, design: .monospaced))
                    .opacity(0.85)
                    .lineLimit(1)
            }
            .containerBackground(for: .widget) { Color.clear }

        case .systemSmall:
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    TuxPixelView(mood: entry.mood, size: 22)
                    Text(entry.userHost)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundStyle(accent)
                        .lineLimit(1)
                }
                Spacer(minLength: 1)
                if entry.mode == .uname {
                    Text("Darwin \(entry.mood.title)")
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundStyle(txt)
                        .lineLimit(1)
                } else {
                    Text("os: \(entry.mood.title)")
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundStyle(txt)
                        .lineLimit(1)
                }
                Text("up:\(entry.uptime) • \(entry.battery)%")
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(txt.opacity(0.85))
                    .lineLimit(1)
                Text(entry.summary)
                    .font(.system(size: 8, design: .monospaced))
                    .foregroundStyle(accent)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Button(intent: WidgetCycleMoodIntent(direction: 1)) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(accent)
                            .frame(maxWidth: .infinity, minHeight: 18)
                            .background(accent.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(intent: WidgetCycleThemeIntent()) {
                        Image(systemName: "paintpalette")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(accent)
                            .frame(maxWidth: .infinity, minHeight: 18)
                            .background(accent.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(intent: WidgetRefreshIntent()) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(accent)
                            .frame(maxWidth: .infinity, minHeight: 18)
                            .background(accent.opacity(0.18), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(11)
            .containerBackground(for: .widget) {
                Color(red: 0.04, green: 0.05, blue: 0.08)
            }

        default:
            VStack(spacing: 6) {
                HStack(spacing: 10) {
                    // Маскот + кнопки < >
                    VStack(spacing: 5) {
                        TuxPixelView(mood: entry.mood, size: 42)
                        HStack(spacing: 4) {
                            Button(intent: WidgetCycleMoodIntent(direction: -1)) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 22, height: 17)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            Button(intent: WidgetCycleMoodIntent(direction: 1)) {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 22, height: 17)
                                    .background(accent.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(width: 54)

                    // Инфо как в Dynamic Island
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(entry.userHost)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                            Spacer(minLength: 2)
                            Text("\(entry.battery)%")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundStyle(accent)
                        }

                        if entry.isExpanded {
                            VStack(alignment: .leading, spacing: 1.5) {
                                Text("hw:  \(entry.model)")
                                Text("cpu: \(entry.cpu)")
                                Text("gpu: \(entry.gpu)")
                                Text("dsk: \(entry.storage) • up: \(entry.uptime)")
                                    .foregroundStyle(accent)
                            }
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundStyle(txt.opacity(0.92))
                            .lineLimit(1)
                        } else if entry.mode == .uname {
                            Text("Darwin \(entry.mood.title) arm64 up:\(entry.uptime)")
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(txt)
                                .lineLimit(2)
                            Text(entry.summary)
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                        } else {
                            Text("os: \(entry.mood.title) • init: \(entry.mood.initSystem)")
                                .font(.system(size: 9.5, design: .monospaced))
                                .foregroundStyle(txt)
                                .lineLimit(1)
                            Text("up: \(entry.uptime) • dsk: \(entry.storage)")
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundStyle(txt.opacity(0.85))
                                .lineLimit(1)
                            Text(entry.summary)
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .foregroundStyle(accent)
                                .lineLimit(1)
                        }

                        // Палитра + кнопки управления
                        HStack(spacing: 3) {
                            ForEach(0..<widgetPalette.count, id: \.self) { i in
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(entry.theme == .native ? widgetPalette[i] : accent.opacity(0.25 + Double(i) * 0.09))
                                    .frame(width: 9, height: 5)
                            }
                            Spacer(minLength: 4)
                            Button(intent: WidgetCycleModeIntent()) {
                                Text(entry.mode.label)
                                    .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                    .foregroundStyle(accent)
                                    .padding(.horizontal, 5)
                                    .frame(height: 17)
                                    .background(accent.opacity(0.16), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: WidgetCycleThemeIntent()) {
                                Image(systemName: "paintpalette")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 20, height: 17)
                                    .background(accent.opacity(0.16), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: WidgetToggleExpandIntent()) {
                                Image(systemName: entry.isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 20, height: 17)
                                    .background(accent.opacity(0.16), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button(intent: WidgetRefreshIntent()) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(accent)
                                    .frame(width: 20, height: 17)
                                    .background(accent.opacity(0.16), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 2)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(12)
            .containerBackground(for: .widget) {
                Color(red: 0.04, green: 0.05, blue: 0.08)
            }
        }
    }
}

struct HomeNeofetchWidget: Widget {
    let kind: String = "HomeNeofetchWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NeofetchProvider()) { entry in
            HomeNeofetchWidgetView(entry: entry)
        }
        .configurationDisplayName("UNIX Island Fetch")
        .description("Полный интерактивный neofetch с маскотами, темами, режимами и железом iPhone")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
