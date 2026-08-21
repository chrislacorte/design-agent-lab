import Foundation

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published private(set) var sessions: [WalkSession] = []

    private let store: WalkStore

    init(store: WalkStore = .shared) {
        self.store = store
        reload()
    }

    func reload() {
        sessions = store.loadAll()
    }

    func save(_ session: WalkSession) {
        sessions = store.save(session)
    }

    func delete(_ session: WalkSession) {
        sessions = store.delete(id: session.id)
    }
}
