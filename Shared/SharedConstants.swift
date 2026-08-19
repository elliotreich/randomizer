import Foundation

enum SharedConstants {
    static let appGroupID = "group.com.elliotreich.randomizer"
    static let lastResultKey = "randomizer.lastResult"
    static let historyKey = "randomizer.history"
    static let listsKey = "randomizer.lists"
    static let selectedListKey = "randomizer.selectedListID"
    static let modeKey = "randomizer.mode"
    static let numberConfigKey = "randomizer.numberConfig"
    static let diceConfigKey = "randomizer.diceConfig"
    static let recentResultsKey = "randomizer.recentResults"

    static var sharedDefaults: UserDefaults {
        if let d = UserDefaults(suiteName: appGroupID) {
            return d
        }
        return .standard
    }

    /// Write-through to both suite and standard for widget fallback without entitlement
    static func set(_ value: Any?, forKey key: String) {
        sharedDefaults.set(value, forKey: key)
        if sharedDefaults != UserDefaults.standard {
            UserDefaults.standard.set(value, forKey: key)
        }
    }

    static func data(forKey key: String) -> Data? {
        sharedDefaults.data(forKey: key) ?? UserDefaults.standard.data(forKey: key)
    }

    static func string(forKey key: String) -> String? {
        sharedDefaults.string(forKey: key) ?? UserDefaults.standard.string(forKey: key)
    }
}
