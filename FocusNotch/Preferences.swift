import Foundation

enum Preferences {
    static let collapseDelayKey = "collapseDelay"
    static let defaultCollapseDelay: TimeInterval = 0.20

    static var collapseDelay: TimeInterval {
        let stored = UserDefaults.standard.double(forKey: collapseDelayKey)
        return stored > 0 ? stored : defaultCollapseDelay
    }
}
