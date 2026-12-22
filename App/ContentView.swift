import ActivityKit
import SwiftUI

struct ContentView: View {
    @State private var currentMood: TuxMood = .idle
    @State private var statusMessage: String = "Готов поселить Tux на островок"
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
                    // Превью Tux
                    VStack(spacing: 10) {
                        TuxPixelView(mood: currentMood, size: 96)
                            .padding(16)
                            .background(Color.black, in: RoundedRectangle(cornerRadius: 24))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(currentMood.tintColor.opacity(0.6), lineWidth: 2)
                            )

                        Text(currentMood.title)
                            .font(.title3.monospaced().bold())
                            .foregroundStyle(currentMood.tintColor)
                    }
                    .padding(.top, 8)

                    // Статус Live Activity и ошибки прямо на экране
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

                    // Кнопки режимов Tux
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(TuxMood.allCases) { mood in
                            Button {
                                setMood(mood)
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: mood.sfSymbol)
                                        .font(.title3)
                                    Text(mood.buttonLabel)
                                        .font(.caption.bold())
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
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

                    // Убрать с островка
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
            .navigationTitle("Tux Island")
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
                    statusMessage = "Обновлено: \(mood.title). Сверни приложение, чтобы увидеть в Dynamic Island."
                }
            }
        } else {
            do {
                let attributes = IslandAttributes(petName: "Tux")
                _ = try Activity<IslandAttributes>.request(
                    attributes: attributes,
                    content: ActivityContent(state: newState, staleDate: nil),
                    pushType: nil
                )
                statusMessage = "Tux запущен (\(mood.title)). Свайпни на рабочий стол!"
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
                statusMessage = "Tux убран с островка."
            }
        }
    }
}
