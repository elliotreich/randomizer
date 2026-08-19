import Foundation

struct HistoryEntry: Codable, Identifiable, Equatable {
    var id: UUID
    var timestamp: Date
    var mode: RandomizerMode
    var title: String
    var detail: String
    var result: String

    init(id: UUID = UUID(), timestamp: Date = Date(), mode: RandomizerMode, title: String, detail: String, result: String) {
        self.id = id
        self.timestamp = timestamp
        self.mode = mode
        self.title = title
        self.detail = detail
        self.result = result
    }

    var timeString: String {
        let f = DateFormatter()
        f.dateStyle = .none
        f.timeStyle = .short
        return f.string(from: timestamp)
    }

    var relativeString: String {
        let r = RelativeDateTimeFormatter()
        r.unitsStyle = .abbreviated
        return r.localizedString(for: timestamp, relativeTo: Date())
    }
}

struct LastResult: Codable, Equatable {
    var mode: RandomizerMode
    var headline: String
    var subline: String
    var timestamp: Date

    init(mode: RandomizerMode, headline: String, subline: String, timestamp: Date = Date()) {
        self.mode = mode
        self.headline = headline
        self.subline = subline
        self.timestamp = timestamp
    }

    static var empty: LastResult {
        LastResult(mode: .lists, headline: "—", subline: "Tap Randomize", timestamp: Date())
    }

    var displayHeadline: String { headline.isEmpty ? "—" : headline }
}
