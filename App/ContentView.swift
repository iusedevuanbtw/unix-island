import ActivityKit
import SwiftUI

struct ContentView: View {
    @State private var currentMood: TuxMood = .tux
    @State private var statusMessage: String = "Выбирай маскота или дистрибутив для Dynamic Island"
    @State private var isError: Bool = false

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        TuxPixelView(mood: currentMood, size: 104)
                            .padding(16)
                            .background(Color.black, in: RoundedRectangle(cornerRadius: 24))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(currentMood.tintColor.opacity(0.7), lineWidth: 2)
                            )

                        Text(currentMood.title)
                            .font(.title3.monospaced().bold())
                            .foregroundStyle(currentMood.tintColor)
                    }
                    .padding(.top, 8)

                    Text(statusMessage)
                        .font(.footnote.monospaced())
                        .foregroundStyle(isError ? .red : .secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            (isError ? Color.red : Color.gray).opacity(0.12),
                            in: RoundedRectangle(cornerRadius: 12)
                        )

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(TuxMood.allCases) { mood in
                            Button {
                                setMood(mood)
                            } label: {
                                VStack(spacing: 6) {
                                    TuxPixelView(mood: mood, size: 32)
                                    Text(mood.buttonLabel)
                                        .font(.caption.bold())
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    currentMood == mood
                                        ? mood.tintColor.opacity(0.25)
                                        : Color.secondary.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            currentMood == mood ? mood.tintColor : .clear,
                                            lineWidth: 1.5
                                        )
                                )
                            }
                            .tint(mood.tintColor)
                        }
                    }

                    Button(role: .destructive) {
                        stopActivity()
                    } label: {
                        Label("Убрать с островка", systemImage: "xmark.circle.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red.opacity(0.85))
                }
                .padding()
            }
            .navigationTitle("UNIX Island")
        }
    }

    private func setMood(_ mood: TuxMood) {
        currentMood = mood
        isError = false

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            isError = true
            statusMessage = "Live Activities выключены в Настройках → IslandPet"
            return
        }

        let newState = IslandAttributes.ContentState(mood: mood, statusText: mood.title)

        if let active = Activity<IslandAttributes>.activities.first {
            Task {
                await active.update(ActivityContent(state: newState, staleDate: nil))
                await MainActor.run {
                    statusMessage = "На острове теперь: \(mood.title)"
                }
            }
        } else {
            do {
                let attributes = IslandAttributes(petName: mood.buttonLabel)
                _ = try Activity<IslandAttributes>.request(
                    attributes: attributes,
                    content: ActivityContent(state: newState, staleDate: nil),
                    pushType: nil
                )
                statusMessage = "Запущено: \(mood.title). Свайпай на рабочий стол!"
            } catch {
                isError = true
                statusMessage = "Ошибка Activity.request: \(error.localizedDescription)"
            }
        }
    }

    private func stopActivity() {
        Task {
            let activities = Activity<IslandAttributes>.activities
            guard !activities.isEmpty else {
                await MainActor.run {
                    isError = false
                    statusMessage = "Активных Live Activity сейчас нет."
                }
                return
            }
            for activity in activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            await MainActor.run {
                isError = false
                statusMessage = "Остров очищен."
            }
        }
    }
}
