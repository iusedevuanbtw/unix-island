import ActivityKit
import PhotosUI
import SwiftUI
import UIKit

private enum AppTab: Int, CaseIterable, Identifiable {
    case mascot = 0
    case terminal = 1
    case hardware = 2
    case island = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .mascot:   return "Маскот"
        case .terminal: return "Терминал"
        case .hardware: return "Железо"
        case .island:   return "Остров"
        }
    }

    var icon: String {
        switch self {
        case .mascot:   return "sparkles"
        case .terminal: return "terminal"
        case .hardware: return "cpu"
        case .island:   return "rectangle.topthird.inset.filled"
        }
    }
}

private struct GlassSurfaceModifier: ViewModifier {
    var cornerRadius: CGFloat = 24
    var accent: Color? = nil

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background(.ultraThinMaterial, in: shape)
            .overlay(
                shape.stroke(
                    LinearGradient(
                        colors: [
                            (accent ?? .white).opacity(0.45),
                            Color.white.opacity(0.14),
                            Color.white.opacity(0.04)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            )
            .shadow(color: .black.opacity(0.28), radius: 18, x: 0, y: 10)
    }
}

private extension View {
    func liquidGlass(cornerRadius: CGFloat = 24, accent: Color? = nil) -> some View {
        modifier(GlassSurfaceModifier(cornerRadius: cornerRadius, accent: accent))
    }
}

private struct SlidingGlassTabBar: View {
    @Binding var selectedTab: AppTab
    let accent: Color

    @State private var isDragging = false
    @State private var dragX: CGFloat? = nil
    @State private var lastHapticTab: AppTab? = nil

    private let hPadding: CGFloat = 6
    private let barHeight: CGFloat = 56
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        GeometryReader { geo in
            let tabs = AppTab.allCases
            let count = CGFloat(tabs.count)
            let innerWidth = max(geo.size.width - hPadding * 2, 1)
            let itemWidth = innerWidth / count

            let baseCenterX = (CGFloat(selectedTab.rawValue) + 0.5) * itemWidth
            let pillCenterX: CGFloat = {
                if let x = dragX {
                    let minX = itemWidth * 0.5
                    let maxX = innerWidth - itemWidth * 0.5
                    return min(max(x - hPadding, minX), maxX)
                }
                return baseCenterX
            }()

            let lensWidth = itemWidth + (isDragging ? 14 : 6)
            let lensHeight = barHeight + (isDragging ? 16 : 6)

            let pillAnim: Animation = isDragging
                ? .interactiveSpring(response: 0.14, dampingFraction: 0.84)
                : .spring(response: 0.34, dampingFraction: 0.76)

            ZStack {
                // Основная стеклянная капсула дока
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule().stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.36), Color.white.opacity(0.08)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.9
                        )
                    )
                    .frame(height: barHeight)
                    .shadow(color: .black.opacity(0.45), radius: 22, x: 0, y: 12)

                // Базовый (неувеличенный) слой иконок
                HStack(spacing: 0) {
                    ForEach(tabs) { tab in
                        VStack(spacing: 3) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 15, weight: .medium))
                            Text(tab.title)
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: itemWidth, height: barHeight)
                    }
                }
                .padding(.horizontal, hPadding)

                // Стеклянная таблетка-лупа (вылезает за пределы бара!)
                ZStack {
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(isDragging ? 0.24 : 0.16),
                                            accent.opacity(0.14),
                                            Color.white.opacity(0.05)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .overlay(
                            Capsule().stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(isDragging ? 0.82 : 0.58),
                                        Color.white.opacity(0.14),
                                        accent.opacity(0.45)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: isDragging ? 1.3 : 1.0
                            )
                        )
                }
                .frame(width: lensWidth, height: lensHeight)
                .shadow(color: .black.opacity(isDragging ? 0.42 : 0.24), radius: isDragging ? 18 : 10, x: 0, y: isDragging ? 8 : 4)
                .shadow(color: accent.opacity(isDragging ? 0.30 : 0.12), radius: 14, x: 0, y: 0)
                .position(x: hPadding + pillCenterX, y: barHeight / 2)
                .animation(pillAnim, value: pillCenterX)
                .animation(.spring(response: 0.24, dampingFraction: 0.76), value: isDragging)

                // Увеличенный слой иконок, обрезанный точно по форме таблетки-лупы
                HStack(spacing: 0) {
                    ForEach(tabs) { tab in
                        VStack(spacing: 3) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 17, weight: .bold))
                            Text(tab.title)
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .frame(width: itemWidth, height: barHeight)
                        .scaleEffect(isDragging ? 1.12 : 1.04)
                    }
                }
                .padding(.horizontal, hPadding)
                .mask {
                    Capsule()
                        .frame(width: lensWidth, height: lensHeight)
                        .position(x: hPadding + pillCenterX, y: barHeight / 2)
                        .animation(pillAnim, value: pillCenterX)
                        .animation(.spring(response: 0.24, dampingFraction: 0.76), value: isDragging)
                }
                .allowsHitTesting(false)
            }
            .frame(height: barHeight)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !isDragging {
                            isDragging = true
                            lastHapticTab = selectedTab
                            haptic.prepare()
                        }
                        dragX = value.location.x

                        let rawIndex = Int((value.location.x - hPadding) / itemWidth)
                        let clamped = min(max(rawIndex, 0), tabs.count - 1)
                        let targetTab = tabs[clamped]

                        if targetTab != selectedTab {
                            selectedTab = targetTab
                            if targetTab != lastHapticTab {
                                haptic.impactOccurred(intensity: 0.7)
                                lastHapticTab = targetTab
                            }
                        }
                    }
                    .onEnded { value in
                        let rawIndex = Int((value.location.x - hPadding) / itemWidth)
                        let clamped = min(max(rawIndex, 0), tabs.count - 1)
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.76)) {
                            selectedTab = tabs[clamped]
                            dragX = nil
                            isDragging = false
                        }
                        lastHapticTab = nil
                    }
            )
        }
        .frame(height: barHeight)
    }
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .mascot

    @State private var currentMood: TuxMood = .voidLinux
    @State private var customStatus: String = ""
    @State private var customOS: String = ""
    @State private var customInit: String = ""
    @State private var userHost: String = "yardg@iphone"
    @State private var phoneLine: String = PhoneStats.summaryLine()
    @State private var phoneUptime: String = PhoneStats.uptimeShort()
    @State private var displayMode: DisplayMode = .neofetch
    @State private var theme: TerminalTheme = .native
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var customImageData: Data?
    @State private var statusMessage: String = "стата iPhone готова"
    @State private var isError: Bool = false

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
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

    private var isIslandActive: Bool {
        Activity<IslandAttributes>.activities.first != nil
    }

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.06)
                .ignoresSafeArea()

            Circle()
                .fill(accent.opacity(0.24))
                .frame(width: 320, height: 320)
                .blur(radius: 100)
                .offset(x: -110, y: -260)
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.5), value: accent)

            Circle()
                .fill(Color.blue.opacity(0.14))
                .frame(width: 280, height: 280)
                .blur(radius: 110)
                .offset(x: 130, y: 260)
                .allowsHitTesting(false)

            VStack(spacing: 12) {
                // Закреплённая шапка
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("UNIX Island")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                        Text(statusMessage)
                            .font(.caption.monospaced())
                            .foregroundStyle(isError ? .red : .white.opacity(0.62))
                            .lineLimit(1)
                    }
                    Spacer()
                    Button {
                        refreshStats()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(
                                Circle().stroke(Color.white.opacity(0.22), lineWidth: 1)
                            )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)

                // Закреплённое превью островка
                previewCard
                    .padding(.horizontal, 16)

                // Свайпаемые страницы категорий
                TabView(selection: $selectedTab) {
                    pageScroll { mascotSection }.tag(AppTab.mascot)
                    pageScroll { terminalSection }.tag(AppTab.terminal)
                    pageScroll { hardwareSection }.tag(AppTab.hardware)
                    pageScroll { islandSection }.tag(AppTab.island)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Плавающий док-слайдер категорий (тап + свайп пальцем)
            VStack {
                Spacer()
                SlidingGlassTabBar(selectedTab: $selectedTab, accent: accent)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .preferredColorScheme(.dark)
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .onChange(of: selectedTab) { _, _ in
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .onChange(of: customStatus) { _, _ in pushUpdateIfActive() }
        .onChange(of: customOS)     { _, _ in pushUpdateIfActive() }
        .onChange(of: customInit)   { _, _ in pushUpdateIfActive() }
        .onChange(of: userHost)     { _, _ in pushUpdateIfActive() }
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
    }

    private func pageScroll<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView(showsIndicators: false) {
            content()
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 100)
        }
    }

    // MARK: - Preview

    private var previewCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.32))
                    .frame(width: 68, height: 68)
                    .blur(radius: 14)
                MascotView(
                    mood: currentMood,
                    size: 58,
                    customImageData: customImageData,
                    theme: theme
                )
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(resolvedHost)
                    .font(.subheadline.monospaced().bold())
                    .foregroundStyle(accent)
                    .lineLimit(1)

                if displayMode == .uname {
                    Text("Darwin \(resolvedOS) arm64 up:\(phoneUptime)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(theme.textColor())
                        .lineLimit(1)
                } else {
                    Text("os: \(resolvedOS) • init: \(resolvedInit)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(theme.textColor().opacity(0.92))
                        .lineLimit(1)
                }

                Text(phoneLine)
                    .font(.caption2.monospaced().bold())
                    .foregroundStyle(accent.opacity(0.95))
                    .lineLimit(1)

                if !resolvedStatus.isEmpty {
                    Text("$ \(resolvedStatus)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(theme.textColor().opacity(0.88))
                        .lineLimit(1)
                }

                HStack(spacing: 3) {
                    ForEach(0..<palette.count, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(theme == .native ? palette[i] : accent.opacity(0.25 + Double(i) * 0.09))
                            .frame(width: 11, height: 5)
                    }
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [accent.opacity(0.65), Color.white.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: accent.opacity(0.16), radius: 22, x: 0, y: 10)
    }

    // MARK: - Sections

    private var mascotSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Label(
                        customImageData == nil ? "Своя картинка" : "Заменить",
                        systemImage: "photo.badge.plus"
                    )
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .liquidGlass(cornerRadius: 16, accent: accent)
                }

                if customImageData != nil {
                    Button(role: .destructive) {
                        customImageData = nil
                        selectedPhotoItem = nil
                        pushUpdateIfActive()
                    } label: {
                        Image(systemName: "trash")
                            .font(.subheadline.bold())
                            .foregroundStyle(.red)
                            .frame(width: 46, height: 42)
                            .liquidGlass(cornerRadius: 16, accent: .red)
                    }
                }
            }

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(TuxMood.allCases) { mood in
                    let isSelected = currentMood == mood && customImageData == nil
                    let moodAccent = theme.accent(for: mood)
                    Button {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            customImageData = nil
                            selectedPhotoItem = nil
                            customOS = ""
                            customInit = ""
                            setMood(mood, keepCustomImage: false)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            TuxPixelView(mood: mood, size: 34)
                            Text(mood.buttonLabel)
                                .font(.caption2.bold())
                                .foregroundStyle(isSelected ? .white : .white.opacity(0.82))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            isSelected ? moodAccent.opacity(0.24) : Color.white.opacity(0.05),
                            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(
                                    isSelected ? moodAccent.opacity(0.85) : Color.white.opacity(0.10),
                                    lineWidth: isSelected ? 1.4 : 0.8
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var terminalSection: some View {
        VStack(spacing: 12) {
            VStack(spacing: 10) {
                Text("Формат вывода")
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Picker("Режим", selection: $displayMode) {
                    ForEach(DisplayMode.allCases) { m in Text(m.label).tag(m) }
                }
                .pickerStyle(.segmented)
                .onChange(of: displayMode) { _, _ in pushUpdateIfActive() }

                Text("Цветовая тема")
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(.white.opacity(0.65))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(TerminalTheme.allCases) { t in
                            let isActive = theme == t
                            let chipColor = t.accent(for: currentMood)
                            Button {
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                                    theme = t
                                    pushUpdateIfActive()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(chipColor)
                                        .frame(width: 8, height: 8)
                                    Text(t.label)
                                        .font(.caption2.monospaced().bold())
                                        .foregroundStyle(isActive ? .white : .white.opacity(0.7))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    isActive ? chipColor.opacity(0.28) : Color.white.opacity(0.06),
                                    in: Capsule()
                                )
                                .overlay(
                                    Capsule().stroke(
                                        isActive ? chipColor.opacity(0.9) : Color.white.opacity(0.12),
                                        lineWidth: isActive ? 1.2 : 0.8
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(16)
            .liquidGlass(cornerRadius: 24)

            VStack(spacing: 10) {
                fieldRow(prefix: "host:", placeholder: "yardg@iphone", text: $userHost)
                HStack(spacing: 8) {
                    fieldRow(prefix: "os:", placeholder: currentMood.title, text: $customOS)
                    fieldRow(prefix: "init:", placeholder: currentMood.initSystem, text: $customInit)
                }

                HStack(spacing: 8) {
                    Text("$")
                        .font(.callout.monospaced().bold())
                        .foregroundStyle(accent)
                    TextField("статус (напр. I use Debian btw)", text: $customStatus)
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
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(14)
            .liquidGlass(cornerRadius: 24)
        }
    }

    private var hardwareSection: some View {
        let hw = PhoneStats.specs()
        return VStack(spacing: 12) {
            VStack(spacing: 0) {
                specRow(label: "Устройство", value: hw.model)
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "CPU", value: hw.cpu)
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "GPU", value: hw.gpu)
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "Экран", value: PhoneStats.screenInfo())
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "ОЗУ", value: PhoneStats.ramUsage())
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "Диск", value: PhoneStats.storageUsage())
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "Локальный IP", value: PhoneStats.localIP())
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "Аптайм", value: phoneUptime)
                Divider().background(Color.white.opacity(0.08))
                specRow(label: "Батарея", value: "\(PhoneStats.batteryPercent())%")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .liquidGlass(cornerRadius: 24)

            Button {
                refreshStats()
            } label: {
                Label("Обновить телеметрию", systemImage: "arrow.clockwise")
                    .font(.subheadline.monospaced().bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(accent.opacity(0.85), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.28), lineWidth: 1)
                    )
            }
        }
    }

    private var islandSection: some View {
        VStack(spacing: 12) {
            Button {
                setMood(currentMood, keepCustomImage: customImageData != nil)
            } label: {
                Label(
                    isIslandActive ? "Обновить Dynamic Island" : "Запустить на Dynamic Island",
                    systemImage: isIslandActive ? "arrow.triangle.2.circlepath" : "play.fill"
                )
                .font(.subheadline.monospaced().bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(accent.opacity(0.85), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.30), lineWidth: 1)
                )
            }

            Button {
                toggleExpandedOnIsland()
            } label: {
                Label("Переключить блок железа на острове", systemImage: "chevron.up.chevron.down")
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .liquidGlass(cornerRadius: 18, accent: accent)
            }
            .disabled(!isIslandActive)
            .opacity(isIslandActive ? 1 : 0.45)

            Button(role: .destructive) {
                stopActivity()
            } label: {
                Label("Убрать с островка", systemImage: "xmark.circle.fill")
                    .font(.subheadline.monospaced().bold())
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .liquidGlass(cornerRadius: 18, accent: .red)
            }
        }
    }

    // MARK: - Helpers

    private func specRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption.monospaced())
                .foregroundStyle(.white.opacity(0.58))
            Spacer()
            Text(value)
                .font(.caption.monospaced().bold())
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .padding(.vertical, 11)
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
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func refreshStats() {
        phoneLine = PhoneStats.summaryLine()
        phoneUptime = PhoneStats.uptimeShort()
        statusMessage = "ok → \(phoneLine) up:\(phoneUptime)"
        isError = false
        pushUpdateIfActive()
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

    private func toggleExpandedOnIsland() {
        guard let active = Activity<IslandAttributes>.activities.first else { return }
        let s = active.content.state
        let nextExpanded = !(s.isExpanded ?? false)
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
            isExpanded: nextExpanded
        )
        Task {
            await active.update(ActivityContent(state: newState, staleDate: nil))
            await MainActor.run {
                statusMessage = nextExpanded ? "блок железа раскрыт" : "блок железа свёрнут"
            }
        }
    }

    private func setMood(_ mood: TuxMood, keepCustomImage: Bool) {
        currentMood = mood
        isError = false
        phoneLine = PhoneStats.summaryLine()
        phoneUptime = PhoneStats.uptimeShort()

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            isError = true
            statusMessage = "Live Activities выключены в Настройках → UNIX Island"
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
            batteryPercent: PhoneStats.batteryPercent(),
            customImageData: keepCustomImage ? customImageData : nil,
            pcURL: phoneUptime,
            pcLine: phoneLine,
            isExpanded: Activity<IslandAttributes>.activities.first?.content.state.isExpanded ?? false
        )

        if let active = Activity<IslandAttributes>.activities.first {
            Task {
                await active.update(ActivityContent(state: state, staleDate: nil))
                await MainActor.run {
                    statusMessage = "updated → \(phoneLine)"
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
