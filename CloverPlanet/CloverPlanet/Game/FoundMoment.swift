import Foundation

struct FoundMoment: Identifiable, Equatable {
    let id: UUID
    let caption: String
    let startedAt: Date

    static let duration: TimeInterval = 2.1

    static let captions = [
        "Four leaves. The planet noticed you.",
        "A quiet rarity. You were looking.",
        "Four. That is enough.",
        "The meadow kept a secret."
    ]

    init(caption: String) {
        self.id = UUID()
        self.caption = caption
        self.startedAt = Date()
    }
}
