import Foundation
import SwiftData

@Model
final class AppSettings {
    var id: UUID
    var availablePoints: Int
    var totalPointsEarned: Int

    init(
        id: UUID = UUID(),
        availablePoints: Int = 0,
        totalPointsEarned: Int = 0
    ) {
        self.id = id
        self.availablePoints = availablePoints
        self.totalPointsEarned = totalPointsEarned
    }
}
