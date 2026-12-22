import SwiftUI
import WidgetKit

struct NeofetchEntry: TimelineEntry {
    let date: Date
    let summary: String
    let uptime: String
    let storage: String
    let battery: Int
    let model: String
    let cpu: String
    let gpu: String
}

struct NeofetchProvider: TimelineProvider {
    func placeholder(in context: Context) -> NeofetchEntry {
        makeEntry()
    }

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

struct HomeNeofetchWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NeofetchEntry

    private let accent = Color(red: 0.48, green: 0.64, blue: 0.97)

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("unix@iphone • \(entry.battery)%")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                Text(entry.summary)
                    .font(.system(size: 9.5, design: .monospaced))
                    .lineLimit(1)
                Text("dsk:\(entry.storage) up:\(entry.uptime)")
                    .font(.system(size: 9, design: .monospaced))
                    .opacity(0.85)
                    .lineLimit(1)
            }
            .containerBackground(for: .widget) { Color.clear }

        case .systemSmall:
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    TuxPixelView(mood: .debian, size: 22)
                    Text("unix@ios")
                        .font(.caption2.monospaced().bold())
                        .foregroundStyle(accent)
                        .lineLimit(1)
                }
                Spacer(minLength: 2)
                Text(entry.model)
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("up:\(entry.uptime) • \(entry.battery)%")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.82))
                    .lineLimit(1)
                Text("dsk:\(entry.storage)")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(accent)
                    .lineLimit(1)
                Text(entry.summary)
                    .font(.system(size: 8.5, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(12)
            .containerBackground(for: .widget) {
                Color(red: 0.05, green: 0.06, blue: 0.09)
            }

        default:
            HStack(spacing: 12) {
                VStack(spacing: 6) {
                    TuxPixelView(mood: .debian, size: 46)
                    Text("\(entry.battery)%")
                        .font(.caption2.monospaced().bold())
                        .foregroundStyle(accent)
                }
                .frame(width: 58)

                VStack(alignment: .leading, spacing: 3) {
                    Text("yardg@iphone")
                        .font(.caption.monospaced().bold())
                        .foregroundStyle(accent)
                    Text("hw:  \(entry.model)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(.white)
                    Text("cpu: \(entry.cpu)")
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.88))
                    Text("gpu: \(entry.gpu)")
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.88))
                    Text("dsk: \(entry.storage) • up: \(entry.uptime)")
                        .font(.system(size: 9.5, design: .monospaced))
                        .foregroundStyle(accent.opacity(0.95))
                    Text(entry.summary)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.72))
                }
                .lineLimit(1)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(14)
            .containerBackground(for: .widget) {
                Color(red: 0.05, green: 0.06, blue: 0.09)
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
        .description("Мини-neofetch с живой статой iPhone на рабочий стол и экран блокировки")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
