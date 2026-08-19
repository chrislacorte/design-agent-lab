import Foundation

final class SessionStore {
    private let defaults: UserDefaults
    private let countKey = "stillmind.sessionCount"
    private let lastDurationKey = "stillmind.lastDurationMinutes"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var completedSessionCount: Int {
        defaults.integer(forKey: countKey)
    }

    var lastDurationMinutes: Int {
        let stored = defaults.integer(forKey: lastDurationKey)
        return stored > 0 ? stored : 5
    }

    func recordCompletion(durationMinutes: Int) {
        let current = defaults.integer(forKey: countKey)
        defaults.set(current + 1, forKey: countKey)
        defaults.set(durationMinutes, forKey: lastDurationKey)
    }

    func resetStatistics() {
        defaults.removeObject(forKey: countKey)
        defaults.removeObject(forKey: lastDurationKey)
    }
}
