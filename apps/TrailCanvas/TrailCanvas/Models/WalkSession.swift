import Foundation

struct WalkSession: Codable, Identifiable, Equatable {
    let id: UUID
    let startedAt: Date
    let endedAt: Date
    let stepCount: Int
    let distanceMeters: Double
    let points: [TrackPoint]

    var duration: TimeInterval {
        endedAt.timeIntervalSince(startedAt)
    }

    var dayLabel: String {
        WalkSession.dayFormatter.string(from: startedAt)
    }

    var title: String {
        "Spur · \(dayLabel)"
    }

    var coordinatesForCesium: [[Double]] {
        points.map { [$0.longitude, $0.latitude, $0.altitude] }
    }

    var cesiumPayload: [String: Any] {
        [
            "id": id.uuidString,
            "coordinates": coordinatesForCesium,
            "stepCount": stepCount,
            "distanceMeters": distanceMeters
        ]
    }

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}
