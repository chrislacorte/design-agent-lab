import CoreMotion
import Foundation

enum WalkStartResult {
    case running
    case denied
    case unavailable
}

/// Step + heading samples live only in RAM while Walk mode is on.
final class WalkMotionManager {
    private var pedometer: CMPedometer?
    private let motion = CMMotionManager()
    private let queue = OperationQueue()
    private let lock = NSLock()

    private var lastStepCount: Int?
    private var pendingMeters: Float = 0
    private var heading: Float = 0
    private var sensitivity: Float = 1
    private var running = false

    var isStepHardwareAvailable: Bool {
        CMPedometer.isStepCountingAvailable()
    }

    init() {
        queue.name = "cloverplanet.walk"
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInteractive
    }

    func setSensitivity(_ value: Float) {
        lock.lock()
        sensitivity = min(2, max(0.5, value))
        lock.unlock()
    }

    func start() -> WalkStartResult {
        if running { return .running }

        if !CMPedometer.isStepCountingAvailable() {
            return .unavailable
        }

        switch CMPedometer.authorizationStatus() {
        case .denied, .restricted:
            return .denied
        default:
            break
        }

        lock.lock()
        lastStepCount = nil
        pendingMeters = 0
        lock.unlock()

        let ped = CMPedometer()
        pedometer = ped
        running = true

        ped.startUpdates(from: Date()) { [weak self] data, error in
            self?.handlePedometer(data: data, error: error)
        }

        if motion.isDeviceMotionAvailable {
            motion.deviceMotionUpdateInterval = 1.0 / 30.0
            motion.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: queue) { [weak self] data, _ in
                guard let data else { return }
                self?.lock.lock()
                self?.heading = Float(data.attitude.yaw)
                self?.lock.unlock()
            }
        }

        if CMPedometer.authorizationStatus() == .denied {
            stop()
            return .denied
        }

        return .running
    }

    func stop() {
        pedometer?.stopUpdates()
        pedometer = nil
        motion.stopDeviceMotionUpdates()
        lock.lock()
        lastStepCount = nil
        pendingMeters = 0
        lock.unlock()
        running = false
    }

    /// Drain queued displacement. Never logs samples.
    func consume() -> (meters: Float, heading: Float) {
        lock.lock()
        let meters = pendingMeters
        pendingMeters = 0
        let yaw = heading
        lock.unlock()
        return (meters, yaw)
    }

    private func handlePedometer(data: CMPedometerData?, error: Error?) {
        if let error {
            let ns = error as NSError
            if ns.domain == CMErrorDomain {
                stop()
            }
            return
        }
        guard let data else { return }
        let steps = data.numberOfSteps.intValue
        lock.lock()
        if let last = lastStepCount {
            let delta = max(0, steps - last)
            pendingMeters += Float(delta) * 0.62 * sensitivity
        }
        lastStepCount = steps
        lock.unlock()
    }
}
