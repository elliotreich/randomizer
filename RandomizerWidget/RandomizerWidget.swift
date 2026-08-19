import WidgetKit
import SwiftUI
import AppIntents

struct RandomizerEntry: TimelineEntry {
    let date: Date
    let result: LastResult
    let historyCount: Int
}

struct RandomizerProvider: TimelineProvider {
    func placeholder(in context: Context) -> RandomizerEntry {
        RandomizerEntry(date: Date(), result: LastResult(mode: .dice, headline: "14", subline: "2d8+2", timestamp: Date()), historyCount: 12)
    }

    func getSnapshot(in context: Context, completion: @escaping (RandomizerEntry) -> Void) {
        completion(entry(for: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RandomizerEntry>) -> Void) {
        let entry = entry(for: Date())
        // Refresh every 30 minutes, but real updates are push via WidgetCenter.reloadAllTimelines on randomize
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func entry(for date: Date) -> RandomizerEntry {
        let last: LastResult
        if let data = SharedConstants.data(forKey: SharedConstants.lastResultKey),
           let decoded = try? JSONDecoder().decode(LastResult.self, from: data) {
            last = decoded
        } else if let data2 = UserDefaults.standard.data(forKey: SharedConstants.lastResultKey),
                  let decoded2 = try? JSONDecoder().decode(LastResult.self, from: data2) {
            last = decoded2
        } else {
            last = .empty
        }
        let histCount: Int
        if let data = SharedConstants.data(forKey: SharedConstants.historyKey),
           let h = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            histCount = h.count
        } else {
            histCount = 0
        }
        return RandomizerEntry(date: date, result: last, historyCount: histCount)
    }
}

struct RandomizerWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: RandomizerProvider.Entry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidget(result: entry.result)
        case .systemMedium:
            MediumWidget(result: entry.result, historyCount: entry.historyCount)
        default:
            MediumWidget(result: entry.result, historyCount: entry.historyCount)
        }
    }
}

struct SmallWidget: View {
    var result: LastResult
    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous).fill(accent.opacity(0.18)).frame(width: 24, height: 24)
                    Image(systemName: result.mode.icon).font(.system(size: 12, weight: .semibold)).foregroundStyle(accent)
                }
                Text(result.mode.rawValue.uppercased())
                    .font(.system(size: 8.5, weight: .semibold, design: .rounded))
                    .tracking(0.6).foregroundStyle(.secondary)
                Spacer()
            }
            Spacer()
            Text(result.displayHeadline)
                .font(.system(size: result.displayHeadline.count > 12 ? 16 : 22, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(result.subline)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            Button(intent: RandomizeIntent()) {
                Label("Randomize", systemImage: "shuffle")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .tint(accent)
        }
        .padding(12)
        .containerBackground(for: .widget) {
            Color(nsColor: .windowBackgroundColor)
        }
    }
    var accent: Color {
        switch result.mode {
        case .wheel: return .pink
        case .lists: return .orange
        case .numbers: return .blue
        case .dice: return .purple
        case .coin: return .teal
        }
    }
}

struct MediumWidget: View {
    var result: LastResult
    var historyCount: Int
    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous).fill(accent.opacity(0.16)).frame(width: 28, height: 28)
                        Image(systemName: result.mode.icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(accent)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Randomizer").font(.system(size: 11, weight: .semibold, design: .rounded))
                        Text(result.mode.rawValue + " · " + result.subline).font(.system(size: 9.5, weight: .medium)).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer()
                }
                Spacer()
                Text(result.displayHeadline)
                    .font(.system(size: result.displayHeadline.count > 24 ? 18 : result.displayHeadline.count > 14 ? 22 : 28, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)
                Text(RelativeDateTimeFormatter().localizedString(for: result.timestamp, relativeTo: Date()) + " · \(historyCount) picks")
                    .font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary)
                Spacer()
            }
            VStack(spacing: 8) {
                Button(intent: RandomizeIntent()) {
                    VStack(spacing: 6) {
                        Image(systemName: "shuffle").font(.system(size: 16, weight: .semibold))
                        Text("Randomize").font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
                .controlSize(.regular)

                Button(intent: RandomizeIntent(mode: .dice)) {
                    Label("Roll Dice", systemImage: "dice.fill").font(.system(size: 10, weight: .medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .frame(width: 120)
        }
        .padding(14)
        .containerBackground(for: .widget) {
            Color(nsColor: .windowBackgroundColor)
        }
    }
    var accent: Color {
        switch result.mode {
        case .wheel: return .pink
        case .lists: return .orange
        case .numbers: return .blue
        case .dice: return .purple
        case .coin: return .teal
        }
    }
}

struct RandomizerWidget: Widget {
    let kind: String = "RandomizerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RandomizerProvider()) { entry in
            RandomizerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Randomizer")
        .description("Your last pick + one-tap Randomize. Works offline, no network needed.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemSmall) {
    RandomizerWidget()
} timeline: {
    RandomizerEntry(date: .now, result: LastResult(mode: .lists, headline: "Ramen", subline: "Lunch Spots", timestamp: .now), historyCount: 7)
    RandomizerEntry(date: .now, result: LastResult(mode: .dice, headline: "17  (6 + 5 + 6)", subline: "3d6", timestamp: .now), historyCount: 12)
}
