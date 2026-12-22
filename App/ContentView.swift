import ActivityKit
import SwiftUI

struct ContentView: View {
    @State private var currentMood: TuxMood = .voidLinux
    @State private var customStatus: String = ""
    @State private var statusMessage: String = "выбирай легенду для Dynamic Island"
    @State private var isError: Bool = false

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    private let palette: [Color] = [
        Color(white: 0.22),
        Color(red: 0.88, green: 0.25, blue: 0.25),
        Color(red: 0.30, green: 0.72, blue: 0.40),
        Color(red: 0.94, green: 0.78, blue: 0.24),
        Color(red: 0.28, green: 0.56, blue: 0.90),
        Color(red: 0.72, green: 0.42, blue: 0.88),
        Color(red: 0.24, green: 0.76, blue: 0.82),
        Color(white: 0.88)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(currentMood.tintColor.opacity(0.28))
                                .frame(width: 78, height: 78)
                                .blur(radius: 16)
                            TuxPixelView(mood: currentMood, size: 68)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("yardg@iphone")
                                .font(.subheadline.monospaced().bold())
                                .foregroundStyle(currentMood.tintColor)
                            Text("────────────")
                                .font(.caption2.monospaced())
                                .foregroundStyle(.gray.opacity(0.5))
                            HStack(spacing: 4) {
                                Text("os:").foregroundStyle(currentMood.tintColor)
                                Text(currentMood.title).foregroundStyle(.white)
                            }
                            .font(.caption.monospaced())
                            HStack(spacing: 4) {
                                Text("init:").foregroundStyle(currentMood.tintColor)
                                Text(currentMood.initSystem).foregroundStyle(.white)
                            }
                            .font(.caption.monospaced())
                            HStack(spacing: 4) {
                                Text("pkg:").foregroundStyle(currentMood.tintColor)
                                Text(currentMood.pkgManager).foregroundStyle(.white)
                            }
                            .font(.caption.monospaced())

                            HStack(spacing: 3) {
                                ForEach(0..<palette.count, id: \.self) { i in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(palette[i])
                                        .frame(width: 12, height: 7)
                                }
                            }
                            .padding(.top, 4)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(16)
                    .background(Color.black, in: RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(currentMood.tintColor.opacity(0.55), lineWidth: 1.5)
                    )

                    HStack(spacing: 8) {
                        Text("$")
                            .font(.callout.monospaced().bold())
                            .foregroundStyle(currentMood.tintColor)
                        TextField("статус (опционально: I use Void btw)", text: $customStatus)
                            .font(.footnote.monospaced())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        if !customStatus.isEmpty {
                            Button {
                                customStatus = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                    Text(statusMessage)
                        .font(.caption.monospaced())
                        .foregroundStyle(isError ? .red : .secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(TuxMood.allCases) { mood in
                            Button {
                                setMood(mood)
                            } label: {
                                VStack(spacing: 6) {
                                    TuxPixelView(mood: mood, size: 34)
                                    Text(mood.buttonLabel)
                                        .font(.caption.bold())
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    currentMood == mood
                                        ? mood.tintColor.opacity(0.24)
                                        : Color.secondary.opacity(0.11),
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
                        Label("убрать с островка", systemImage: "xmark.circle.fill")
                            .font(.subheadline.monospaced().bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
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

        let trimmed = customStatus.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = trimmed.isEmpty ? mood.title : trimmed

        if let active = Activity<IslandAttributes>.activities.first {
            let newState = IslandAttributes.ContentState(
                mood: mood,
                statusText: label,
                startedAt: active.content.state.startedAt
            )
            Task {
                await active.update(ActivityContent(state: newState, staleDate: nil))
                await MainActor.run {
                    statusMessage = "updated → \(mood.title) [\(mood.initSystem)]"
                }
            }
        } else {
            let newState = IslandAttributes.ContentState(
                mood: mood,
                statusText: label,
                startedAt: Date()
            )
            do {
                let attributes = IslandAttributes(petName: mood.buttonLabel)
                _ = try Activity<IslandAttributes>.request(
                    attributes: attributes,
                    content: ActivityContent(state: newState, staleDate: nil),
                    pushType: nil
                )
                statusMessage = "started → \(mood.title). свайпай на рабочий стол"
            } catch {
                isError = true
                statusMessage = "ошибка: \(error.localizedDescription)"
            }
        }
    }

    private func stopActivity() {
        Task {
            let activities = Activity<IslandAttributes>.activities
            guard !activities.isEmpty else {
                await MainActor.run {
                    isError = false
                    statusMessage = "остров и так пуст"
                }
                return
            }
            for activity in activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            await MainActor.run {
                isError = false
                statusMessage = "остров очищен"
            }
        }
    }
}
