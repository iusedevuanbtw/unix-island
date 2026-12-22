import ActivityKit
import PhotosUI
import SwiftUI
import UIKit

struct ContentView: View {
    @State private var currentMood: TuxMood = .voidLinux
    @State private var customStatus: String = ""
    @State private var customOS: String = ""
    @State private var customInit: String = ""
    @State private var userHost: String = "yardg@iphone"
    @State private var pcURL: String = "http://192.168.0.84:8765"
    @State private var pcLine: String = ""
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
    private var resolvedOS: String {
        let t = customOS.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? currentMood.title : t
    }
    private var resolvedInit: String {
        let t = customInit.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? currentMood.initSystem : t
    }
    private var resolvedHost: String {
        let t = userHost.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "yardg@iphone" : t
    }
    private var resolvedStatus: String {
        customStatus.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Превью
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
                            Text(resolvedHost)
                                .font(.subheadline.monospaced().bold())
                                .foregroundStyle(accent)
                            if displayMode == .uname {
                                Text("Darwin \(resolvedOS) arm64 bat:\(currentBattery())%")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(theme.textColor())
                                    .lineLimit(2)
                            } else {
                                Text("os: \(resolvedOS)")
                                    .font(.caption.monospaced())
                                    .foregroundStyle(theme.textColor())
                                Text("init: \(resolvedInit) • pkg: \(currentMood.pkgManager)")
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(theme.textColor().opacity(0.85))
                            }
                            if !pcLine.isEmpty {
                                Text(pcLine)
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(accent.opacity(0.95))
                                    .lineLimit(1)
                            }
                            if !resolvedStatus.isEmpty {
                                Text("$ \(resolvedStatus)")
                                    .font(.caption2.monospaced().bold())
                                    .foregroundStyle(accent.opacity(0.95))
                                    .lineLimit(1)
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

                    // Режим и тема
                    VStack(spacing: 8) {
                        Picker("Режим", selection: $displayMode) {
                            ForEach(DisplayMode.allCases) { m in Text(m.label).tag(m) }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: displayMode) { _, _ in pushUpdateIfActive() }

                        Picker("Тема", selection: $theme) {
                            ForEach(TerminalTheme.allCases) { t in Text(t.label).tag(t) }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: theme) { _, _ in pushUpdateIfActive() }
                    }

                    // PC agent URL + кнопка pull
                    HStack(spacing: 8) {
                        fieldRow(prefix: "pc:", placeholder: "http://192.168.0.84:8765", text: $pcURL)
                        Button {
                            pullPCStats()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .font(.caption.bold())
                                .padding(.vertical, 10)
                                .padding(.horizontal, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(accent)
                    }

                    fieldRow(prefix: "host:", placeholder: "yardg@iphone", text: $userHost)

                    HStack(spacing: 8) {
                        fieldRow(prefix: "os:", placeholder: currentMood.title, text: $customOS)
                        fieldRow(prefix: "init:", placeholder: currentMood.initSystem, text: $customInit)
                    }

                    HStack(spacing: 8) {
                        Text("$")
                            .font(.callout.monospaced().bold())
                            .foregroundStyle(accent)
                        TextField("статус (напр. I use Void btw)", text: $customStatus)
                            .font(.footnote.monospaced())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        if !customStatus.isEmpty {
                            Button { customStatus = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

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
                                    statusMessage = "картинка сжата до \(compressed.count)B"
                                    setMood(currentMood, keepCustomImage: true)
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
                                customOS = ""
                                customInit = ""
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
            .onChange(of: customStatus) { _, _ in pushUpdateIfActive() }
            .onChange(of: customOS)     { _, _ in pushUpdateIfActive() }
            .onChange(of: customInit)   { _, _ in pushUpdateIfActive() }
            .onChange(of: userHost)     { _, _ in pushUpdateIfActive() }
            .onChange(of: pcURL)        { _, _ in pushUpdateIfActive() }
        }
    }

    private func fieldRow(prefix: String, placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 6) {
            Text(prefix)
                .font(.caption.monospaced().bold())
                .foregroundStyle(accent)
            TextField(placeholder, text: text)
                .font(.footnote.monospaced())
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }

    private func pullPCStats() {
        statusMessage = "стучусь на \(pcURL)..."
        isError = false
        Task {
            if let line = await PCStatsFetcher.fetch(from: pcURL) {
                await MainActor.run {
                    pcLine = line
                    statusMessage = "pc ok → \(line)"
                    pushUpdateIfActive()
                }
            } else {
                await MainActor.run {
                    isError = true
                    statusMessage = "не достучался до \(pcURL) (запущен pc_stats.py?)"
                }
            }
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

        let state = IslandAttributes.ContentState(
            mood: mood,
            statusText: resolvedStatus,
            osName: resolvedOS,
            initName: resolvedInit,
            startedAt: Activity<IslandAttributes>.activities.first?.content.state.startedAt ?? Date(),
            userHost: resolvedHost,
            mode: displayMode,
            theme: theme,
            batteryPercent: currentBattery(),
            customImageData: keepCustomImage ? customImageData : nil,
            pcURL: pcURL.trimmingCharacters(in: .whitespacesAndNewlines),
            pcLine: pcLine.isEmpty ? nil : pcLine
        )

        if let active = Activity<IslandAttributes>.activities.first {
            Task {
                await active.update(ActivityContent(state: state, staleDate: nil))
                await MainActor.run {
                    statusMessage = "updated → \(resolvedOS) [\(resolvedInit)]"
                }
            }
        } else {
            do {
                let attributes = IslandAttributes(petName: mood.buttonLabel)
                _ = try Activity<IslandAttributes>.request(
                    attributes: attributes,
                    content: ActivityContent(state: state, staleDate: nil),
                    pushType: nil
                )
                statusMessage = "started → \(resolvedOS). свайпай на рабочий стол"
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
