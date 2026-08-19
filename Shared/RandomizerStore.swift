import Foundation
import Combine
import WidgetKit

@MainActor
final class RandomizerStore: ObservableObject {
    @Published var mode: RandomizerMode {
        didSet { persistMode() }
    }
    @Published var lists: [ListPreset] {
        didSet { persistLists() }
    }
    @Published var selectedListID: UUID? {
        didSet { persistSelectedList() }
    }
    @Published var numberConfig: NumberConfig {
        didSet { persistNumberConfig() }
    }
    @Published var diceConfig: DiceConfig {
        didSet { persistDiceConfig() }
    }
    @Published var history: [HistoryEntry] {
        didSet { persistHistory() }
    }
    @Published var lastResult: LastResult {
        didSet { persistLastResult() }
    }

    // Transient UI state (not persisted)
    @Published var isRolling: Bool = false
    @Published var rollDisplay: String = ""

    init() {
        // Load persisted or defaults
        self.mode = Self.loadMode()
        self.lists = Self.loadLists()
        self.selectedListID = Self.loadSelectedListID()
        self.numberConfig = Self.loadNumberConfig()
        self.diceConfig = Self.loadDiceConfig()
        self.history = Self.loadHistory()
        self.lastResult = Self.loadLastResult()

        // Ensure at least default lists exist
        if lists.isEmpty {
            lists = ListPreset.presets
            if let first = lists.first { selectedListID = first.id }
        } else if selectedListID == nil || !lists.contains(where: { $0.id == selectedListID }) {
            selectedListID = lists.first?.id
        }
    }

    var selectedList: ListPreset? {
        get { lists.first(where: { $0.id == selectedListID }) }
        set {
            if let v = newValue { selectedListID = v.id }
        }
    }

    func addToHistory(_ entry: HistoryEntry) {
        history.insert(entry, at: 0)
        if history.count > 50 { history = Array(history.prefix(50)) }
    }

    // MARK: - Persistence

    private static func loadMode() -> RandomizerMode {
        guard let raw = SharedConstants.string(forKey: SharedConstants.modeKey),
              let m = RandomizerMode(rawValue: raw) else { return .wheel }
        return m
    }
    private func persistMode() {
        SharedConstants.set(mode.rawValue, forKey: SharedConstants.modeKey)
    }

    private static func loadLists() -> [ListPreset] {
        guard let data = SharedConstants.data(forKey: SharedConstants.listsKey) else { return [] }
        return (try? JSONDecoder().decode([ListPreset].self, from: data)) ?? []
    }
    private func persistLists() {
        if let data = try? JSONEncoder().encode(lists) {
            SharedConstants.set(data, forKey: SharedConstants.listsKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func loadSelectedListID() -> UUID? {
        guard let s = SharedConstants.string(forKey: SharedConstants.selectedListKey) else { return nil }
        return UUID(uuidString: s)
    }
    private func persistSelectedList() {
        SharedConstants.set(selectedListID?.uuidString, forKey: SharedConstants.selectedListKey)
    }

    private static func loadNumberConfig() -> NumberConfig {
        guard let data = SharedConstants.data(forKey: SharedConstants.numberConfigKey),
              let c = try? JSONDecoder().decode(NumberConfig.self, from: data) else { return NumberConfig() }
        return c
    }
    private func persistNumberConfig() {
        if let data = try? JSONEncoder().encode(numberConfig) {
            SharedConstants.set(data, forKey: SharedConstants.numberConfigKey)
        }
    }

    private static func loadDiceConfig() -> DiceConfig {
        guard let data = SharedConstants.data(forKey: SharedConstants.diceConfigKey),
              let c = try? JSONDecoder().decode(DiceConfig.self, from: data) else { return DiceConfig() }
        return c
    }
    private func persistDiceConfig() {
        if let data = try? JSONEncoder().encode(diceConfig) {
            SharedConstants.set(data, forKey: SharedConstants.diceConfigKey)
        }
    }

    private static func loadHistory() -> [HistoryEntry] {
        guard let data = SharedConstants.data(forKey: SharedConstants.historyKey),
              let h = try? JSONDecoder().decode([HistoryEntry].self, from: data) else { return [] }
        return h
    }
    private func persistHistory() {
        if let data = try? JSONEncoder().encode(history) {
            SharedConstants.set(data, forKey: SharedConstants.historyKey)
        }
    }

    private static func loadLastResult() -> LastResult {
        guard let data = SharedConstants.data(forKey: SharedConstants.lastResultKey),
              let r = try? JSONDecoder().decode(LastResult.self, from: data) else { return .empty }
        return r
    }
    private func persistLastResult() {
        if let data = try? JSONEncoder().encode(lastResult) {
            SharedConstants.set(data, forKey: SharedConstants.lastResultKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Actions

    func randomize() {
        guard !isRolling else { return }
        isRolling = true
        let mode = mode
        let isWheel = mode == .wheel

        Task { @MainActor in
            if isWheel {
                // Wheel gets a dramatic 2.6s spin — many scratch values to keep the display alive
                for i in 0..<32 {
                    rollDisplay = Self.scratchValue(for: mode, lists: lists, selectedID: selectedListID, numberConfig: numberConfig, diceConfig: diceConfig)
                    try? await Task.sleep(nanoseconds: i < 20 ? 45_000_000 : 90_000_000)
                }
            } else {
                for _ in 0..<6 {
                    rollDisplay = Self.scratchValue(for: mode, lists: lists, selectedID: selectedListID, numberConfig: numberConfig, diceConfig: diceConfig)
                    try? await Task.sleep(nanoseconds: 45_000_000)
                }
            }

            let result = Self.computeResult(for: mode, lists: lists, selectedID: selectedListID, numberConfig: numberConfig, diceConfig: diceConfig)
            self.lastResult = LastResult(mode: mode, headline: result.headline, subline: result.subline)
            self.addToHistory(HistoryEntry(mode: mode, title: result.headline, detail: result.subline, result: result.headline))
            self.rollDisplay = result.headline
            // Keep isRolling true a touch longer for wheel so the wheel can settle visually
            if isWheel {
                try? await Task.sleep(nanoseconds: 700_000_000)
            }
            self.isRolling = false
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // Pure function for widget / intents
    static func computeResult(for mode: RandomizerMode, lists: [ListPreset], selectedID: UUID?, numberConfig: NumberConfig, diceConfig: DiceConfig) -> (headline: String, subline: String) {
        switch mode {
        case .wheel, .lists:
            let list = lists.first(where: { $0.id == selectedID }) ?? lists.first
            guard let list = list else { return ("No list", "Create a list first") }
            let items = list.items.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            guard !items.isEmpty else { return ("Empty list", list.name) }
            let pick = items.randomElement()!
            return (pick, list.name)

        case .numbers:
            let c = numberConfig.normalized
            var nums: [Int] = []
            if c.allowDuplicates {
                nums = (0..<c.count).map { _ in Int.random(in: c.min...c.max) }
            } else {
                let range = Array(c.min...c.max)
                if c.count >= range.count {
                    nums = range.shuffled()
                } else {
                    nums = Array(range.shuffled().prefix(c.count))
                }
            }
            if c.sorted { nums.sort() }
            let headline = nums.map(String.init).joined(separator: "  ·  ")
            let sub = c.count == 1 ? "\(c.min) – \(c.max)" : "\(c.count) × \(c.min)…\(c.max)" + (c.allowDuplicates ? "" : " · unique") + (c.sorted ? " · sorted" : "")
            return (headline, sub)

        case .dice:
            let c = diceConfig.normalized
            let rolls = (0..<c.count).map { _ in Int.random(in: 1...c.sides) }
            let sum = rolls.reduce(0, +) + c.modifier
            let rollsStr = rolls.map(String.init).joined(separator: " + ")
            let headline: String
            if c.count == 1 && c.modifier == 0 {
                headline = "\(rolls[0])"
            } else if c.modifier == 0 {
                headline = "\(sum)  (\(rollsStr))"
            } else {
                let mod = c.modifier > 0 ? "+\(c.modifier)" : "\(c.modifier)"
                headline = "\(sum)  (\(rollsStr) \(mod))"
            }
            let sub = c.notation + " · " + (c.sides == 100 ? "d100" : "d\(c.sides)")
            return (headline, sub)

        case .coin:
            let isHeads = Bool.random()
            let h = isHeads ? "Heads" : "Tails"
            let det = isHeads ? "HEADS · 50/50" : "TAILS · 50/50"
            // Add streak flavor occasionally
            return (h, det)
        }
    }

    static func scratchValue(for mode: RandomizerMode, lists: [ListPreset], selectedID: UUID?, numberConfig: NumberConfig, diceConfig: DiceConfig) -> String {
        switch mode {
        case .wheel, .lists:
            let list = lists.first(where: { $0.id == selectedID }) ?? lists.first
            return list?.items.randomElement() ?? "—"
        case .numbers:
            let c = numberConfig.normalized
            return String(Int.random(in: c.min...c.max))
        case .dice:
            return String(Int.random(in: 1...diceConfig.sides))
        case .coin:
            return Bool.random() ? "Heads" : "Tails"
        }
    }

    // For Widget Intent direct randomization without @Published dance
    static func performIntentRandomize(modeOverride: RandomizerMode? = nil) -> LastResult {
        let mode = modeOverride ?? loadMode()
        let lists = loadLists().isEmpty ? ListPreset.presets : loadLists()
        let sel = loadSelectedListID() ?? lists.first?.id
        let n = loadNumberConfig()
        let d = loadDiceConfig()
        let r = computeResult(for: mode, lists: lists, selectedID: sel, numberConfig: n, diceConfig: d)
        let result = LastResult(mode: mode, headline: r.headline, subline: r.subline)
        if let data = try? JSONEncoder().encode(result) {
            SharedConstants.set(data, forKey: SharedConstants.lastResultKey)
        }
        // Also push to history
        var hist = loadHistory()
        hist.insert(HistoryEntry(mode: mode, title: r.headline, detail: r.subline, result: r.headline), at: 0)
        if hist.count > 50 { hist = Array(hist.prefix(50)) }
        if let data = try? JSONEncoder().encode(hist) {
            SharedConstants.set(data, forKey: SharedConstants.historyKey)
        }
        WidgetCenter.shared.reloadAllTimelines()
        return result
    }
}
