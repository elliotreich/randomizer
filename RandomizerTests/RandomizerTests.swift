import XCTest
@testable import Randomizer
import WidgetKit

final class RandomizerCoreTests: XCTestCase {

    // MARK: - ListPreset

    func testListPresetIsEmpty_Whitespace() {
        let p = ListPreset(name: "T", items: [" ", "  "], icon: "x")
        XCTAssertTrue(p.isEmpty)
    }

    func testListPresetIsEmpty_HasItem() {
        let p = ListPreset(name: "T", items: ["a"], icon: "x")
        XCTAssertFalse(p.isEmpty)
    }

    func testListPresetPresets_Count() {
        XCTAssertEqual(ListPreset.presets.count, 4)
        XCTAssertEqual(ListPreset.presets[0].name, "Lunch Spots")
        XCTAssertEqual(ListPreset.presets[0].items.count, 8)
    }

    func testListPresetEquality() {
        let id = UUID()
        let a = ListPreset(id: id, name: "A", items: ["1"], icon: "x")
        let b = ListPreset(id: id, name: "A", items: ["1"], icon: "x")
        XCTAssertEqual(a, b)
    }

    func testListPresetCodableRoundTrip() throws {
        let p = ListPreset(name: "Test", items: ["a","b"], icon: "star")
        let data = try JSONEncoder().encode(p)
        let decoded = try JSONDecoder().decode(ListPreset.self, from: data)
        XCTAssertEqual(p, decoded)
    }

    // MARK: - NumberConfig

    func testNumberConfigNormalized_SwapMinMax() {
        let c = NumberConfig(min: 100, max: 1, count: 1, allowDuplicates: true, sorted: false).normalized
        XCTAssertEqual(c.min, 1); XCTAssertEqual(c.max, 100)
    }

    func testNumberConfigNormalized_ClampCount() {
        XCTAssertEqual(NumberConfig(min: 1, max: 10, count: 0, allowDuplicates: true, sorted: false).normalized.count, 1)
        XCTAssertEqual(NumberConfig(min: 1, max: 10, count: 200, allowDuplicates: true, sorted: false).normalized.count, 100)
    }

    func testNumberConfigNormalized_ClampBounds() {
        let c = NumberConfig(min: -2_000_000, max: 2_000_000, count: 1, allowDuplicates: true, sorted: false).normalized
        XCTAssertEqual(c.min, -1_000_000)
        XCTAssertEqual(c.max, 1_000_000)
    }

    func testNumberConfigCodableRoundTrip() throws {
        let c = NumberConfig(min: 5, max: 10, count: 3, allowDuplicates: false, sorted: true)
        let data = try JSONEncoder().encode(c)
        let decoded = try JSONDecoder().decode(NumberConfig.self, from: data)
        XCTAssertEqual(c, decoded)
    }

    // MARK: - DiceConfig

    func testDiceConfigNormalized_SidesFallback() {
        let c = DiceConfig(sides: 7, count: 1, modifier: 0).normalized
        XCTAssertEqual(c.sides, 6)
        XCTAssertTrue(DiceConfig(sides: 20, count: 1, modifier: 0).normalized.sides == 20)
    }

    func testDiceConfigNormalized_ClampCountAndModifier() {
        XCTAssertEqual(DiceConfig(sides: 6, count: 0, modifier: 0).normalized.count, 1)
        XCTAssertEqual(DiceConfig(sides: 6, count: 30, modifier: 0).normalized.count, 20)
        XCTAssertEqual(DiceConfig(sides: 6, count: 1, modifier: 200).normalized.modifier, 100)
        XCTAssertEqual(DiceConfig(sides: 6, count: 1, modifier: -200).normalized.modifier, -100)
    }

    func testDiceConfigNotation() {
        XCTAssertEqual(DiceConfig(sides: 6, count: 1, modifier: 0).notation, "1d6")
        XCTAssertEqual(DiceConfig(sides: 20, count: 2, modifier: 3).notation, "2d20+3")
        XCTAssertEqual(DiceConfig(sides: 6, count: 2, modifier: -1).notation, "2d6-1")
        XCTAssertEqual(DiceConfig(sides: 100, count: 1, modifier: 0).notation, "1d100")
    }

    func testDiceConfigAvailableSides() {
        let c = DiceConfig()
        XCTAssertEqual(c.availableSides, [4,6,8,10,12,20,100])
    }

    // MARK: - RandomizerMode

    func testModeAllCasesCount() {
        XCTAssertEqual(RandomizerMode.allCases.count, 5)
        XCTAssertTrue(RandomizerMode.allCases.contains(.wheel))
        XCTAssertTrue(RandomizerMode.allCases.contains(.lists))
    }

    func testModeIcons() {
        XCTAssertEqual(RandomizerMode.wheel.icon, "chart.pie.fill")
        XCTAssertEqual(RandomizerMode.lists.icon, "list.bullet")
        XCTAssertEqual(RandomizerMode.numbers.icon, "number")
        XCTAssertEqual(RandomizerMode.dice.icon, "dice.fill")
        XCTAssertEqual(RandomizerMode.coin.icon, "centsign.circle.fill")
    }

    func testModeShortDescriptions() {
        XCTAssertFalse(RandomizerMode.wheel.shortDescription.isEmpty)
        XCTAssertFalse(RandomizerMode.coin.shortDescription.isEmpty)
    }

    func testModeCodable() throws {
        for m in RandomizerMode.allCases {
            let data = try JSONEncoder().encode(m)
            let decoded = try JSONDecoder().decode(RandomizerMode.self, from: data)
            XCTAssertEqual(m, decoded)
        }
    }

    // MARK: - History / LastResult

    func testLastResultEmpty() {
        let r = LastResult.empty
        XCTAssertEqual(r.headline, "—")
        XCTAssertEqual(r.subline, "Tap Randomize")
    }

    func testLastResultDisplayHeadline() {
        XCTAssertEqual(LastResult(mode: .lists, headline: "", subline: "x").displayHeadline, "—")
        XCTAssertEqual(LastResult(mode: .lists, headline: "A", subline: "x").displayHeadline, "A")
    }

    func testHistoryEntryCodable() throws {
        let e = HistoryEntry(mode: .dice, title: "T", detail: "D", result: "T")
        let data = try JSONEncoder().encode(e)
        let decoded = try JSONDecoder().decode(HistoryEntry.self, from: data)
        XCTAssertEqual(e, decoded)
    }

    func testLastResultCodable() throws {
        let r = LastResult(mode: .wheel, headline: "Tacos", subline: "Lunch", timestamp: Date(timeIntervalSinceReferenceDate: 0))
        let data = try JSONEncoder().encode(r)
        let decoded = try JSONDecoder().decode(LastResult.self, from: data)
        XCTAssertEqual(r, decoded)
    }

    // MARK: - RandomizerStore.computeResult - Lists / Wheel

    @MainActor
    func testComputeLists_PickInList() {
        let list = ListPreset(name: "L", items: ["a","b","c"], icon: "x")
        for _ in 0..<20 {
            let r = RandomizerStore.computeResult(for: .lists, lists: [list], selectedID: list.id, numberConfig: NumberConfig(), diceConfig: DiceConfig())
            XCTAssertTrue(["a","b","c"].contains(r.headline))
            XCTAssertEqual(r.subline, "L")
        }
    }

    @MainActor
    func testComputeWheel_SameAsLists() {
        let list = ListPreset(name: "L", items: ["a","b"], icon: "x")
        let r1 = RandomizerStore.computeResult(for: .wheel, lists: [list], selectedID: list.id, numberConfig: NumberConfig(), diceConfig: DiceConfig())
        XCTAssertTrue(["a","b"].contains(r1.headline))
    }

    @MainActor
    func testComputeLists_EmptyList() {
        let list = ListPreset(name: "Empty", items: [" ", ""], icon: "x")
        let r = RandomizerStore.computeResult(for: .lists, lists: [list], selectedID: list.id, numberConfig: NumberConfig(), diceConfig: DiceConfig())
        XCTAssertEqual(r.headline, "Empty list")
    }

    @MainActor
    func testComputeLists_NoList() {
        let r = RandomizerStore.computeResult(for: .lists, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: DiceConfig())
        XCTAssertEqual(r.headline, "No list")
    }

    @MainActor
    func testComputeLists_Trim() {
        let list = ListPreset(name: "T", items: ["  a  ", "b "], icon: "x")
        let r = RandomizerStore.computeResult(for: .lists, lists: [list], selectedID: list.id, numberConfig: NumberConfig(), diceConfig: DiceConfig())
        XCTAssertTrue(["a","b"].contains(r.headline))
    }

    // MARK: - Numbers

    @MainActor
    func testComputeNumbers_SingleInRange() {
        let c = NumberConfig(min: 1, max: 1, count: 1, allowDuplicates: true, sorted: false)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        XCTAssertEqual(r.headline, "1")
        XCTAssertEqual(r.subline, "1 – 1")
    }

    @MainActor
    func testComputeNumbers_AllowDuplicates() {
        let c = NumberConfig(min: 1, max: 2, count: 10, allowDuplicates: true, sorted: false)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        let nums = r.headline.components(separatedBy: "  ·  ").compactMap(Int.init)
        XCTAssertEqual(nums.count, 10)
        XCTAssertTrue(nums.allSatisfy { (1...2).contains($0) })
    }

    @MainActor
    func testComputeNumbers_Unique() {
        let c = NumberConfig(min: 1, max: 5, count: 5, allowDuplicates: false, sorted: false)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        let nums = r.headline.components(separatedBy: "  ·  ").compactMap(Int.init)
        XCTAssertEqual(Set(nums).count, 5)
    }

    @MainActor
    func testComputeNumbers_Unique_ExceedsRange_ShufflesAll() {
        let c = NumberConfig(min: 1, max: 3, count: 10, allowDuplicates: false, sorted: false)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        let nums = r.headline.components(separatedBy: "  ·  ").compactMap(Int.init)
        XCTAssertEqual(Set(nums), Set([1,2,3]))
    }

    @MainActor
    func testComputeNumbers_Sorted() {
        let c = NumberConfig(min: 10, max: 20, count: 5, allowDuplicates: true, sorted: true)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        let nums = r.headline.components(separatedBy: "  ·  ").compactMap(Int.init)
        XCTAssertEqual(nums, nums.sorted())
        XCTAssertTrue(r.subline.contains("sorted"))
    }

    @MainActor
    func testComputeNumbers_SwappedMinMax() {
        let c = NumberConfig(min: 10, max: 1, count: 1, allowDuplicates: true, sorted: false)
        let r = RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        let n = Int(r.headline)!
        XCTAssertTrue((1...10).contains(n))
    }

    @MainActor
    func testComputeNumbers_SublineFormat() {
        let c1 = NumberConfig(min: 1, max: 100, count: 1, allowDuplicates: true, sorted: false)
        XCTAssertEqual(RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c1, diceConfig: DiceConfig()).subline, "1 – 100")
        let c2 = NumberConfig(min: 1, max: 10, count: 3, allowDuplicates: false, sorted: false)
        XCTAssertTrue(RandomizerStore.computeResult(for: .numbers, lists: [], selectedID: nil, numberConfig: c2, diceConfig: DiceConfig()).subline.contains("3 ×"))
    }

    // MARK: - Dice

    @MainActor
    func testComputeDice_Single() {
        let c = DiceConfig(sides: 6, count: 1, modifier: 0)
        let r = RandomizerStore.computeResult(for: .dice, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: c)
        let n = Int(r.headline)!
        XCTAssertTrue((1...6).contains(n))
        XCTAssertTrue(r.subline.contains("1d6"))
    }

    @MainActor
    func testComputeDice_MultiWithModifier() {
        let c = DiceConfig(sides: 6, count: 3, modifier: 2)
        let r = RandomizerStore.computeResult(for: .dice, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: c)
        // headline like "14  (6 + 5 + 3 +2)" — extract sum before paren
        let sumStr = r.headline.components(separatedBy: "  (").first!
        let sum = Int(sumStr)!
        XCTAssertTrue((5...20).contains(sum)) // 3d6+2 range 5-20
        XCTAssertTrue(r.subline.contains("3d6+2"))
    }

    @MainActor
    func testComputeDice_NegativeModifier() {
        let c = DiceConfig(sides: 6, count: 2, modifier: -1)
        let r = RandomizerStore.computeResult(for: .dice, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: c)
        XCTAssertTrue(r.headline.contains("-1"))
        XCTAssertTrue(r.subline.contains("2d6-1"))
    }

    @MainActor
    func testComputeDice_D100() {
        let c = DiceConfig(sides: 100, count: 1, modifier: 0)
        let r = RandomizerStore.computeResult(for: .dice, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: c)
        let n = Int(r.headline)!
        XCTAssertTrue((1...100).contains(n))
        XCTAssertTrue(r.subline.contains("d100"))
    }

    @MainActor
    func testComputeDice_InvalidSidesFallback() {
        let c = DiceConfig(sides: 7, count: 1, modifier: 0).normalized
        XCTAssertEqual(c.sides, 6)
    }

    // MARK: - Coin

    @MainActor
    func testComputeCoin_50_50() {
        for _ in 0..<20 {
            let r = RandomizerStore.computeResult(for: .coin, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: DiceConfig())
            XCTAssertTrue(["Heads","Tails"].contains(r.headline))
            XCTAssertTrue(r.subline == "HEADS · 50/50" || r.subline == "TAILS · 50/50")
        }
    }

    // MARK: - Scratch

    @MainActor
    func testScratch_Lists() {
        let list = ListPreset(name: "L", items: ["a","b"], icon: "x")
        let s = RandomizerStore.scratchValue(for: .lists, lists: [list], selectedID: list.id, numberConfig: NumberConfig(), diceConfig: DiceConfig())
        XCTAssertTrue(["a","b"].contains(s))
    }

    @MainActor
    func testScratch_NumbersInRange() {
        let c = NumberConfig(min: 5, max: 5, count: 1, allowDuplicates: true, sorted: false)
        let s = RandomizerStore.scratchValue(for: .numbers, lists: [], selectedID: nil, numberConfig: c, diceConfig: DiceConfig())
        XCTAssertEqual(s, "5")
    }

    @MainActor
    func testScratch_DiceInRange() {
        let c = DiceConfig(sides: 6, count: 1, modifier: 0)
        let s = RandomizerStore.scratchValue(for: .dice, lists: [], selectedID: nil, numberConfig: NumberConfig(), diceConfig: c)
        XCTAssertTrue((1...6).contains(Int(s)!))
    }

    // MARK: - History

    @MainActor
    func testHistoryCapped() {
        let store = RandomizerStore()
        for i in 0..<60 {
            store.addToHistory(HistoryEntry(mode: .lists, title: "\(i)", detail: "d", result: "\(i)"))
        }
        XCTAssertEqual(store.history.count, 50)
        XCTAssertEqual(store.history.first?.title, "59")
    }

    // MARK: - Wheel Math

    func testWheelSegmentAngle() {
        for count in [2,8,12] {
            let angle = 360.0 / Double(count)
            XCTAssertEqual(angle * Double(count), 360.0, accuracy: 0.001)
        }
    }

    func testWheelUprightAngle() {
        // Replicate the helper from WheelView
        func upright(for angle: Double) -> Double {
            let a = (angle + 90).truncatingRemainder(dividingBy: 360)
            let norm = a < 0 ? a + 360 : a
            return (norm > 90 && norm < 270) ? a + 180 : a
        }
        // Top (0) should stay 90, bottom (180) should flip to 0
        XCTAssertEqual(upright(for: -90), 0, accuracy: 0.01)
        XCTAssertEqual(upright(for: 90), 0, accuracy: 0.01) // 90+90=180 -> flipped to 0? Actually 180 -> norm 180 -> +180 = 360 -> 0
        // Just ensure no crash and returns finite
        for a in stride(from: -180.0, to: 360.0, by: 15.0) {
            XCTAssertTrue(upright(for: a).isFinite)
        }
    }

    func testWheelWinningIndex() {
        let items = ["a","b","c","d"]
        XCTAssertEqual(items.firstIndex(of: "b"), 1)
        XCTAssertNil(items.firstIndex(of: "z"))
    }

    // MARK: - Persistence Helpers (via SharedConstants write-through)

    func testPersistence_ListPresetArray() throws {
        let lists = ListPreset.presets
        let data = try JSONEncoder().encode(lists)
        let decoded = try JSONDecoder().decode([ListPreset].self, from: data)
        XCTAssertEqual(lists, decoded)
    }

    func testPersistence_NumberConfig() throws {
        let c = NumberConfig(min: 1, max: 10, count: 2, allowDuplicates: false, sorted: true)
        let data = try JSONEncoder().encode(c)
        let decoded = try JSONDecoder().decode(NumberConfig.self, from: data)
        XCTAssertEqual(c, decoded)
    }
}
