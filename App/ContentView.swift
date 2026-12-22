import ActivityKit
import PhotosUI
import SwiftUI
import UIKit

struct ContentView: View {
    @State private var currentMood: TuxMood = .voidLinux
    @State private var customStatus: String = ""
    @State private var userHost: String = "yardg@iphone"
    @State private var displayMode: DisplayMode = .neofetch
    @State private var theme: TerminalTheme = .native
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var customImageData: Data?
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

    private var accent: Color { theme.accent(for: currentMood) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Превью в стиле терминала
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.28))
                                .frame(width: 74, height: 74)
                                .blur(radius: 15)
                            MascotView(
                                mood: currentMood,
                                size: 64,
                                customImageData: customImageData,
                                theme: theme
                            )
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(userHost.isEmpty ? "yardg@iphone" : userHost)
                                .font(.subheadline.monospaced().bold())
                                .foregroundStyle(accent)
                            if displayMode == .uname {
                                Text("Darwin \(currentMood.shortTag) arm64 bat:\(currentBattery())%")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(theme.textColor())
                                    .lineLimit(2)
                            } else {
                                Text("os: \(currentMood.title)")
                                    .font(.caption.monospaced())
                                    .foregroundStyle(theme.textColor())
                                Text("init: \(currentMood.initSystem) • pkg: \(currentMood.pkgManager)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(theme.textColor().opacity(0.85))
                                Text("bat: \(currentBattery())% • mode: \(displayMode.label)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.gray)
                            }

                            HStack(spacing: 3) {
                                ForEach(0..<palette.count, id: \.self) { i in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(theme == .native ? palette[i] : accent.opacity(0.25 + Double(i) * 0.09))
                                        .frame(width: 12, height: 6)
                                }
                            }
                            .padding(.top, 3)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(Color.black, in: RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(accent.opacity(0.55), lineWidth: 1.5)
                    )

                    // Переключатели режима и темы
                    VStack(spacing: 8) {
                        Picker("Режим", selection: $displayMode) {
                            ForEach(DisplayMode.allCases) { m in
                                Text(m.label).tag(m)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: displayMode) { _, _ in pushUpdateIfActive() }

                        Picker("Тема", selection: $theme) {
                            ForEach(TerminalTheme.allCases) { t in
                                Text(t.label).tag(t)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: theme) { _, _ in pushUpdateIfActive() }
                    }

                    // user@host и свой статус
                    HStack(spacing: 8) {
                        Text("host:")
                            .font(.caption.monospaced().bold())
                            .foregroundStyle(accent)
                        TextField("yardg@iphone", text: $userHost)
                            .font(.footnote.monospaced())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .onSubmit { pushUpdateIfActive() }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                    HStack(spacing: 8) {
                        Text("$")
                            .font(.callout.monospaced().bold())
                            .foregroundStyle(accent)
                        TextField("статус (опционально: I use Void btw)", text: $customStatus)
                            .font(.footnote.monospaced())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .onSubmit { pushUpdateIfActive() }
                        if !customStatus.isEmpty {
                            Button { customStatus = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                    // Загрузка своей картинки
                    HStack(spacing: 10) {
                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label(
                                customImageData == nil ? "своя картинка" : "заменить картинку",
                                systemImage: "photo.badge.plus"
                            )
                            .font(.caption.monospaced().bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                        }
                        .buttonStyle(.bordered)
                        .tint(accent)

                        if customImageData != nil {
                            Button(role: .destructive) {
                                customImageData = nil
                                selectedPhotoItem = nil
                                pushUpdateIfActive()
                            } label: {
                                Image(systemName: "trash")
                                    .padding(.vertical, 9)
                                    .padding(.horizontal, 12)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .onChange(of: selectedPhotoItem) { _, item in
                        guard let item else { return }
                        Task {
                            if let raw = try? await item.loadTransferable(type: Data.self),
                               let compressed = compressForActivity(raw) {
                                await MainActor.run {
                                    customImageData = compressed
                                    statusMessage = "картинка сжата до \(compressed.count)B (лимит ~4KB)"
                                    setMood(currentMood, keepCustomImage: true)
                                }
                            } else {
                                await MainActor.run {
                                    isError = true
                                    statusMessage = "не удалось сжать картинку"
                                }
                            }
                        }
                    }

                    Text(statusMessage)
                        .font(.caption.monospaced())
                        .foregroundStyle(isError ? .red : .secondary)
                        .multilineTextAlignment(.center)

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(TuxMood.allCases) { mood in
                            Button {
                                customImageData = nil
                                selectedPhotoItem = nil
                                setMood(mood, keepCustomImage: false)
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
                                    currentMood == mood && customImageData == nil
                                        ? theme.accent(for: mood).opacity(0.24)
                                        : Color.secondary.opacity(0.11),
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(
                                            currentMood == mood && customImageData == nil
                                                ? theme.accent(for: mood) : .clear,
                                            lineWidth: 1.5
                                        )
                                )
                            }
                            .tint(theme.accent(for: mood))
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

    private func currentBattery() -> Int {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        return level >= 0 ? Int(level * 100) : 100
    }

    private func compressForActivity(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let targetSize = CGSize(width: 64, height: 64)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        for q in stride(from: 0.55, through: 0.15, by: -0.1) {
            if let jpeg = resized.jpegData(compressionQuality: q), jpeg.count <= 2600 {
                return jpeg
            }
        }
        return resized.jpegData(compressionQuality: 0.12)
    }

    private func pushUpdateIfActive() {
        guard Activity<IslandAttributes>.activities.first != nil else { return }
        setMood(currentMood, keepCustomImage: customImageData != nil)
    }

    private func setMood(_ mood: TuxMood, keepCustomImage: Bool) {
        currentMood = mood
        isError = false

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            isError = true
            statusMessage = "Live Activities выключены в Настройках → IslandPet"
            return
        }

        let trimmed = customStatus.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = trimmed.isEmpty ? mood.title : trimmed
        let host = userHost.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalHost = host.isEmpty ? "yardg@iphone" : host
        let imgData = keepCustomImage ? customImageData : nil

        if let active = Activity<IslandAttributes>.activities.first {
            let newState = IslandAttributes.ContentState(
                mood: mood,
                statusText: label,
                startedAt: active.content.state.startedAt,
                userHost: finalHost,
                mode: displayMode,
                theme: theme,
                batteryPercent: currentBattery(),
                customImageData: imgData
            )
            Task {
                await active.update(ActivityContent(state: newState, staleDate: nil))
                await MainActor.run {
                    statusMessage = "updated → \(mood.title) [\(displayMode.label) / \(theme.label)]"
                }
            }
        } else {
            let newState = IslandAttributes.ContentState(
                mood: mood,
                statusText: label,
                startedAt: Date(),
                userHost: finalHost,
                mode: displayMode,
                theme: theme,
                batteryPercent: currentBattery(),
                customImageData: imgData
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
            for activity in Activity<IslandAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            await MainActor.run {
                isError = false
                statusMessage = "остров очищен"
            }
        }
    }
}
