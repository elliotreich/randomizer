import Foundation

enum RandomizerMode: String, CaseIterable, Codable, Identifiable {
    case wheel = "Wheel"
    case lists = "Lists"
    case numbers = "Numbers"
    case dice = "Dice"
    case coin = "Coin"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .wheel: return "chart.pie.fill"
        case .lists: return "list.bullet"
        case .numbers: return "number"
        case .dice: return "dice.fill"
        case .coin: return "centsign.circle.fill"
        }
    }

    var sfSymbol: String { icon }

    var shortDescription: String {
        switch self {
        case .wheel: return "Spin the wheel"
        case .lists: return "Pick from any list"
        case .numbers: return "Range & quantity"
        case .dice: return "D4 — D100"
        case .coin: return "Heads or tails"
        }
    }
}
