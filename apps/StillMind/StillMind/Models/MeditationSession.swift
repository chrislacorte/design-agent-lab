import Foundation

struct MeditationSession: Equatable, Codable {
    let durationMinutes: Int
    let completedAt: Date

    init(durationMinutes: Int, completedAt: Date = Date()) {
        self.durationMinutes = durationMinutes
        self.completedAt = completedAt
    }
}
