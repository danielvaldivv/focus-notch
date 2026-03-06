import Foundation

/// Centralized app preferences with UserDefaults backing.
enum Preferences {
    // MARK: - Keys
    static let collapseDelayKey = "collapseDelay"

    // MARK: - Defaults
    static let defaultCollapseDelay: TimeInterval = 0.20

    // MARK: - Accessors

    /// Collapse delay in seconds, read at call time so changes are immediate.
    static var collapseDelay: TimeInterval {
        let stored = UserDefaults.standard.double(forKey: collapseDelayKey)
        return stored > 0 ? stored : defaultCollapseDelay
    }
}
