import Foundation

struct TrackPoint: Codable, Equatable, Hashable {
    let latitude: Double
    let longitude: Double
    let altitude: Double
    let timestamp: Date

    var coordinateArray: [Double] {
        [longitude, latitude, altitude]
    }
}
