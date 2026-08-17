import Foundation

@MainActor
final class QuickNoteViewModel: ObservableObject {
    @Published var text: String

    private let store: NoteStore

    var characterCount: Int {
        text.count
    }

    init(store: NoteStore = NoteStore()) {
        self.store = store
        self.text = store.load()
    }

    func save(text: String) {
        self.text = text
        store.save(text: text)
    }

    func clear() {
        text = ""
        store.clear()
    }
}
