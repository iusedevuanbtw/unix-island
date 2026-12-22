import ActivityKit
import AppIntents
import Foundation

struct PCStatsResponse: Decodable {
    let cpu: Int
    let ram: String
    let ip: String
    let host: String
}

enum PCStatsFetcher {
    static func fetch(from urlString: String) async -> String? {
        let trimmed = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let url = URL(string: trimmed) else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 3.0
        guard let (data, _) = try? await URLSession.shared.data(for: req),
              let stats = try? JSONDecoder().decode(PCStatsResponse.self, from: data) else {
            return nil
        }
        return "cpu:\(stats.cpu)% ram:\(stats.ram) \(stats.ip)"
    }
}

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
            batteryPercent: s.batteryPercent,
            customImageData: nil,
            pcURL: s.pcURL,
            pcLine: s.pcLine
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}

struct RefreshPCStatsIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Обновить статы ПК"
    static var description = IntentDescription("Подтягивает CPU, RAM и IP с локального ПК")

    init() {}

    func perform() async throws -> some IntentResult {
        guard let active = Activity<IslandAttributes>.activities.first else {
            return .result()
        }
        let s = active.content.state
        guard let url = s.pcURL, let line = await PCStatsFetcher.fetch(from: url) else {
            return .result()
        }
        let newState = IslandAttributes.ContentState(
            mood: s.mood,
            statusText: s.statusText,
            osName: s.osName,
            initName: s.initName,
            startedAt: s.startedAt,
            userHost: s.userHost,
            mode: s.mode,
            theme: s.theme,
            batteryPercent: s.batteryPercent,
            customImageData: s.customImageData,
            pcURL: s.pcURL,
            pcLine: line
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}
