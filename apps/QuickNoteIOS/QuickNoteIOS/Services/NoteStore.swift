import Foundation

final class NoteStore {
    private let defaults: UserDefaults
    private let key = "quicknote-ios.text"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> String {
        defaults.string(forKey: key) ?? ""
    }

    func save(text: String) {
        defaults.set(text, forKey: key)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
