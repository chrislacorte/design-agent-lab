import CoreLocation
import Foundation

/// Session-only GPS tracking. Points live in memory until the user saves an artwork.
final class LocationTracker: NSObject, ObservableObject {
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var points: [TrackPoint] = []
    @Published private(set) var isTracking = false
    @Published private(set) var lastError: String?

    private let manager = CLLocationManager()
    private var lastRecordedAt: Date?
    private let minimumInterval: TimeInterval = 2
    private let minimumDistance: CLLocationDistance = 4

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 3
        manager.activityType = .fitness
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        lastError = nil
        points = []
        lastRecordedAt = nil
        isTracking = true
        manager.startUpdatingLocation()
    }

    func stop() {
        isTracking = false
        manager.stopUpdatingLocation()
    }

    /// Simulator/demo injection only.
    func setDemoPoints(_ demoPoints: [TrackPoint]) {
        points = demoPoints
        isTracking = false
    }

    var totalDistanceMeters: Double {
        guard points.count > 1 else { return 0 }
        var total: Double = 0
        for index in 1..<points.count {
            let previous = CLLocation(latitude: points[index - 1].latitude, longitude: points[index - 1].longitude)
            let current = CLLocation(latitude: points[index].latitude, longitude: points[index].longitude)
            total += previous.distance(from: current)
        }
        return total
    }

    private func appendIfNeeded(_ location: CLLocation) {
        guard location.horizontalAccuracy >= 0, location.horizontalAccuracy <= 35 else { return }

        if let last = points.last {
            let previous = CLLocation(latitude: last.latitude, longitude: last.longitude)
            if previous.distance(from: location) < minimumDistance { return }
        }

        if let lastRecordedAt, location.timestamp.timeIntervalSince(lastRecordedAt) < minimumInterval {
            return
        }

        lastRecordedAt = location.timestamp
        points.append(
            TrackPoint(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                altitude: location.altitude,
                timestamp: location.timestamp
            )
        )
    }
}

extension LocationTracker: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isTracking, let location = locations.last else { return }
        appendIfNeeded(location)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        lastError = error.localizedDescription
    }
}
