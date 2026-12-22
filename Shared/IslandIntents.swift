import ActivityKit
import AppIntents
import Foundation

struct CycleMoodIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Сменить маскота"
    static var description = IntentDescription("Переключает UNIX-маскота прямо в Dynamic Island")

    @Parameter(title: "Direction")
    var direction: Int

    init() {
        self.direction = 1
    }

    init(direction: Int) {
        self.direction = direction
    }

    func perform() async throws -> some IntentResult {
        guard let active = Activity<IslandAttributes>.activities.first else {
            return .result()
        }

        let all = TuxMood.allCases
        let currentState = active.content.state
        let currentIndex = all.firstIndex(of: currentState.mood) ?? 0
        let count = all.count
        let nextIndex = (currentIndex + direction + count) % count
        let nextMood = all[nextIndex]

        let newState = IslandAttributes.ContentState(
            mood: nextMood,
            statusText: nextMood.title,
            startedAt: currentState.startedAt,
            userHost: currentState.userHost,
            mode: currentState.mode,
            theme: currentState.theme,
            batteryPercent: currentState.batteryPercent,
            customImageData: nil
        )
        await active.update(ActivityContent(state: newState, staleDate: nil))
        return .result()
    }
}
