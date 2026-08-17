import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID
    var name: String
    var sortOrder: Int

    var project: Project?

    init(
        id: UUID = UUID(),
        name: String,
        sortOrder: Int = 0,
        project: Project? = nil
    ) {
        self.id = id
        self.name = name
        self.sortOrder = sortOrder
        self.project = project
    }
}
