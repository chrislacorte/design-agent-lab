import Foundation

struct Note: Equatable, Codable {
    let text: String
    let updatedAt: Date

    init(text: String, updatedAt: Date = Date()) {
        self.text = text
        self.updatedAt = updatedAt
    }
}
