import Foundation

/// Persists only user-saved walk artworks on device. No background location history.
final class WalkStore {
    static let shared = WalkStore()

    private let defaultsKey = "trailcanvas.savedSessions"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadAll() -> [WalkSession] {
        guard
            let data = defaults.data(forKey: defaultsKey),
            let sessions = try? JSONDecoder().decode([WalkSession].self, from: data)
        else {
            return []
        }
        return sessions.sorted { $0.startedAt > $1.startedAt }
    }

    @discardableResult
    func save(_ session: WalkSession) -> [WalkSession] {
        var sessions = loadAll()
        sessions.removeAll { $0.id == session.id }
        sessions.insert(session, at: 0)
        persist(sessions)
        return sessions
    }

    @discardableResult
    func delete(id: UUID) -> [WalkSession] {
        let sessions = loadAll().filter { $0.id != id }
        persist(sessions)
        return sessions
    }

    func deleteAll() {
        defaults.removeObject(forKey: defaultsKey)
    }

    private func persist(_ sessions: [WalkSession]) {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        defaults.set(data, forKey: defaultsKey)
    }
}
