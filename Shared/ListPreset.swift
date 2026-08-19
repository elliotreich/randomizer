import Foundation

struct ListPreset: Codable, Identifiable, Equatable, Hashable {
    var id: UUID
    var name: String
    var items: [String]
    var icon: String
    var createdAt: Date

    init(id: UUID = UUID(), name: String, items: [String], icon: String = "list.bullet", createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.items = items
        self.icon = icon
        self.createdAt = createdAt
    }

    var isEmpty: Bool { items.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.isEmpty }

    static var presets: [ListPreset] {
        [
            ListPreset(name: "Lunch Spots", items: ["Sushi", "Tacos", "Pizza", "Salad", "Burgers", "Thai", "Ramen", "Deli"], icon: "takeoutbag.and.cup.and.straw.fill"),
            ListPreset(name: "Team Standup", items: ["Alex", "Maya", "Jordan", "Casey", "Riley", "Quinn", "Avery"], icon: "person.3.fill"),
            ListPreset(name: "Weekend Ideas", items: ["Hike", "Museum", "Movie", "Brunch", "Bike Ride", "Bookstore", "Park Picnic"], icon: "mountain.2.fill"),
            ListPreset(name: "Yes / No / Maybe", items: ["Yes", "No", "Maybe", "Ask again later"], icon: "questionmark.circle.fill"),
        ]
    }
}

struct NumberConfig: Codable, Equatable {
    var min: Int
    var max: Int
    var count: Int
    var allowDuplicates: Bool
    var sorted: Bool

    init(min: Int = 1, max: Int = 100, count: Int = 1, allowDuplicates: Bool = true, sorted: Bool = false) {
        self.min = min
        self.max = max
        self.count = count
        self.allowDuplicates = allowDuplicates
        self.sorted = sorted
    }

    var normalized: NumberConfig {
        var c = self
        if c.min > c.max { Swift.swap(&c.min, &c.max) }
        c.count = Swift.max(1, Swift.min(c.count, 100))
        c.min = Swift.max(-1_000_000, Swift.min(c.min, 1_000_000))
        c.max = Swift.max(-1_000_000, Swift.min(c.max, 1_000_000))
        return c
    }
}

struct DiceConfig: Codable, Equatable {
    var sides: Int
    var count: Int
    var modifier: Int

    init(sides: Int = 6, count: Int = 1, modifier: Int = 0) {
        self.sides = sides
        self.count = count
        self.modifier = modifier
    }

    var availableSides: [Int] { [4, 6, 8, 10, 12, 20, 100] }

    var normalized: DiceConfig {
        var c = self
        c.count = Swift.max(1, Swift.min(c.count, 20))
        c.modifier = Swift.max(-100, Swift.min(c.modifier, 100))
        if !availableSides.contains(c.sides) { c.sides = 6 }
        return c
    }

    var notation: String {
        var s = "\(count)d\(sides)"
        if modifier > 0 { s += "+\(modifier)" }
        if modifier < 0 { s += "\(modifier)" }
        return s
    }
}
