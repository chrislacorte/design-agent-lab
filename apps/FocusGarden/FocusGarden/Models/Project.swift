import Foundation
import SwiftData

@Model
final class Project {
    var id: UUID
    var name: String
    var colorHex: String
    var sortOrder: Int
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Category.project)
    var categories: [Category]

    @Relationship(deleteRule: .cascade, inverse: \FocusSession.project)
    var sessions: [FocusSession]

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String = "#34C759",
        sortOrder: Int = 0,
        createdAt: Date = Date(),
        categories: [Category] = [],
        sessions: [FocusSession] = []
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.categories = categories
        self.sessions = sessions
    }

    var totalTrackedSeconds: Int {
        sessions.reduce(0) { $0 + $1.actualSeconds }
    }
}
