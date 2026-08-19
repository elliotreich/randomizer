import AppIntents
import WidgetKit

struct RandomizeIntent: AppIntent, WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Randomize"
    static var description = IntentDescription("Pick a new random value using your current Randomizer settings.")

    // Allow picking a specific mode from widget configuration if desired
    @Parameter(title: "Mode", description: "Override the current mode. Leave empty to use the last mode.", default: nil)
    var mode: RandomizerModeIntent?

    init() {}
    init(mode: RandomizerMode) {
        self.mode = RandomizerModeIntent(mode)
    }

    func perform() async throws -> some IntentResult {
        let override: RandomizerMode? = mode?.toMode
        _ = await MainActor.run {
            RandomizerStore.performIntentRandomize(modeOverride: override)
        }
        return .result()
    }
}

enum RandomizerModeIntent: String, AppEnum {
    case wheel = "Wheel"
    case lists = "Lists"
    case numbers = "Numbers"
    case dice = "Dice"
    case coin = "Coin"

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Mode")
    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .wheel: "Wheel",
        .lists: "Lists",
        .numbers: "Numbers",
        .dice: "Dice",
        .coin: "Coin",
    ]

    var toMode: RandomizerMode {
        switch self {
        case .wheel: return .wheel
        case .lists: return .lists
        case .numbers: return .numbers
        case .dice: return .dice
        case .coin: return .coin
        }
    }
    init(_ mode: RandomizerMode) {
        switch mode {
        case .wheel: self = .wheel
        case .lists: self = .lists
        case .numbers: self = .numbers
        case .dice: self = .dice
        case .coin: self = .coin
        }
    }
}
