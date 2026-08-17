import Foundation
import SwiftData

@Model
final class FocusSession {
    var id: UUID
    var plannedSeconds: Int
    var actualSeconds: Int
    var startedAt: Date
    var completedAt: Date?
    var pointsEarned: Int
    var wasCompleted: Bool

    var project: Project?
    var category: Category?

    init(
        id: UUID = UUID(),
        plannedSeconds: Int,
        actualSeconds: Int = 0,
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        pointsEarned: Int = 0,
        wasCompleted: Bool = false,
        project: Project? = nil,
        category: Category? = nil
    ) {
        self.id = id
        self.plannedSeconds = plannedSeconds
        self.actualSeconds = actualSeconds
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.pointsEarned = pointsEarned
        self.wasCompleted = wasCompleted
        self.project = project
        self.category = category
    }
}
