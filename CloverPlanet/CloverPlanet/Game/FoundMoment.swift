import Foundation

enum CloverKind: String, CaseIterable, Identifiable {
    case three
    case four

    var id: String { rawValue }

    var leafCount: Int {
        switch self {
        case .three: return 3
        case .four: return 4
        }
    }

    var title: String {
        switch self {
        case .three: return "Three-leaf"
        case .four: return "Four-leaf"
        }
    }
}

struct FocusedClover: Equatable, Identifiable {
    let id: UInt64
    let kind: CloverKind
}

struct SpecimenMoment: Identifiable, Equatable {
    let id: UUID
    let kind: CloverKind
    let caption: String
    let startedAt: Date

    static let duration: TimeInterval = 2.35

    static let fourCaptions = [
        "Four leaves. The planet noticed you.",
        "A quiet rarity. You were looking.",
        "Four. That is enough.",
        "The meadow kept a secret."
    ]

    static let threeCaptions = [
        "Three leaves. Still worth keeping.",
        "A common clover. Into the rucksack.",
        "Green, ordinary, kept."
    ]

    init(kind: CloverKind, caption: String) {
        self.id = UUID()
        self.kind = kind
        self.caption = caption
        self.startedAt = Date()
    }
}
