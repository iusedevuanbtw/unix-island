import ActivityKit
import AppIntents
import Foundation

struct CycleMoodIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Сменить маскота"
    static var description = IntentDescription("Переключает UNIX-маскота прямо в Dynamic Island")

    @Parameter(title: "Direction")
    var direction: Int

    init() { self.direction = 1 }
    init(direction: Int) { self.direction = direction }

    func perform() async throws -> some IntentResult {
        guard let active = Activity<IslandAttributes>.activities.first else {
            return .result()
        }

        let all = TuxMood.allCases
        let s = active.content.state
        let currentIndex = all.firstIndex(of: s.mood) ?? 0
        let nextMood = all[(currentIndex + direction + all.count) % all.count]

        let newState = IslandAttributes.ContentState(
            mood: nextMood,
            statusText: s.statusText,
            osName: nextMood.title,
            initName: nextMood.initSystem,
            startedAt: s.startedAt,
            userHost: s.userHost,
            mode: s.mode,
            theme: s.theme,
            batteryPercent: PhoneStats.batteryPercent(),
            customImageData: nil,
            pcURL: PhoneStats.uptimeShort(),
            pcLine: PhoneStats.summaryLine(),
            isExpanded: s.isExpanded
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}

struct RefreshPCStatsIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Обновить стату телефона"
    static var description = IntentDescription("Обновляет RAM, IP, заряд и аптайм iPhone")

    init() {}

    func perform() async throws -> some IntentResult {
        guard let active = Activity<IslandAttributes>.activities.first else {
            return .result()
        }
        let s = active.content.state
        let newState = IslandAttributes.ContentState(
            mood: s.mood,
            statusText: s.statusText,
            osName: s.osName,
            initName: s.initName,
            startedAt: s.startedAt,
            userHost: s.userHost,
            mode: s.mode,
            theme: s.theme,
            batteryPercent: PhoneStats.batteryPercent(),
            customImageData: s.customImageData,
            pcURL: PhoneStats.uptimeShort(),
            pcLine: PhoneStats.summaryLine(),
            isExpanded: s.isExpanded
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}

struct ToggleExpandIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Показать/скрыть железо"
    static var description = IntentDescription("Раскрывает CPU, GPU, диск и экран на Dynamic Island")

    init() {}

    func perform() async throws -> some IntentResult {
        guard let active = Activity<IslandAttributes>.activities.first else {
            return .result()
        }
        let s = active.content.state
        let expanded = !(s.isExpanded ?? false)
        let newState = IslandAttributes.ContentState(
            mood: s.mood,
            statusText: s.statusText,
            osName: s.osName,
            initName: s.initName,
            startedAt: s.startedAt,
            userHost: s.userHost,
            mode: s.mode,
            theme: s.theme,
            batteryPercent: PhoneStats.batteryPercent(),
            customImageData: s.customImageData,
            pcURL: PhoneStats.uptimeShort(),
            pcLine: PhoneStats.summaryLine(),
            isExpanded: expanded
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}


struct UnixIslandShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: RefreshPCStatsIntent(),
            phrases: [
                "Обнови стату в \(.applicationName)",
                "Refresh stats in \(.applicationName)"
            ],
            shortTitle: "Обновить стату",
            systemImageName: "arrow.clockwise"
        )
        AppShortcut(
            intent: CycleMoodIntent(),
            phrases: [
                "Смени маскота в \(.applicationName)",
                "Next mascot in \(.applicationName)"
            ],
            shortTitle: "Сменить маскота",
            systemImageName: "sparkles"
        )
    }
}
