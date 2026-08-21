import Foundation

@MainActor
final class WalkViewModel: ObservableObject {
    enum Phase: Equatable {
        case idle
        case tracking
        case preview
    }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var elapsedSeconds = 0
    @Published var showPermissionAlert = false

    let locationTracker = LocationTracker()
    let stepCounter = StepCounter()

    private var sessionStart: Date?
    private var timer: Timer?

    var stepCount: Int { stepCounter.stepCount }
    var pointCount: Int { locationTracker.points.count }
    var distanceMeters: Double { locationTracker.totalDistanceMeters }

    var formattedElapsed: String {
        let minutes = elapsedSeconds / 60
        let seconds = elapsedSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedDistance: String {
        if distanceMeters >= 1000 {
            return String(format: "%.2f km", distanceMeters / 1000)
        }
        return String(format: "%.0f m", distanceMeters)
    }

    func requestPermissionsIfNeeded() {
        switch locationTracker.authorizationStatus {
        case .notDetermined:
            locationTracker.requestPermission()
        case .denied, .restricted:
            showPermissionAlert = true
        default:
            break
        }
    }

    func startWalk() {
        requestPermissionsIfNeeded()
        guard !showPermissionAlert else { return }

        sessionStart = Date()
        phase = .tracking
        elapsedSeconds = 0
        locationTracker.start()
        stepCounter.start(from: sessionStart ?? Date())
        startTimer()
    }

    func stopWalk() {
        locationTracker.stop()
        stepCounter.stop()
        stopTimer()
        phase = .preview
    }

    func discardPreview() {
        phase = .idle
        sessionStart = nil
        elapsedSeconds = 0
    }

    func buildSession() -> WalkSession? {
        guard
            let sessionStart,
            locationTracker.points.count >= 2
        else {
            return nil
        }

        return WalkSession(
            id: UUID(),
            startedAt: sessionStart,
            endedAt: Date(),
            stepCount: stepCounter.stepCount,
            distanceMeters: locationTracker.totalDistanceMeters,
            points: locationTracker.points
        )
    }

    /// Demo track for simulator testing without GPS movement.
    func injectDemoTrack() {
        sessionStart = Date().addingTimeInterval(-600)
        phase = .preview
        elapsedSeconds = 600

        let centerLat = 52.5200
        let centerLon = 13.4050
        var demoPoints: [TrackPoint] = []
        for index in 0..<24 {
            let angle = Double(index) / 24 * Double.pi * 2
            let radius = 0.0018 + Double(index % 5) * 0.00015
            demoPoints.append(
                TrackPoint(
                    latitude: centerLat + sin(angle) * radius,
                    longitude: centerLon + cos(angle) * radius * 1.4,
                    altitude: Double(index) * 2,
                    timestamp: sessionStart!.addingTimeInterval(Double(index) * 25)
                )
            )
        }
        locationTracker.stop()
        stepCounter.stop()
        locationTracker.setDemoPoints(demoPoints)
        stepCounter.setDemoSteps(842)
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.elapsedSeconds += 1
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
