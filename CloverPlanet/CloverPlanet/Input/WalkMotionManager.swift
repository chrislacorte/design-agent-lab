import CoreMotion
import Foundation

enum WalkStartResult {
    case running
    case denied
    case unavailable
}

/// Step + heading samples live only in RAM while Walk mode is on.
///
/// `CMPedometerEvent` is pause/resume, not a per-step signal, so live
/// displacement uses acceleration peaks (immediate) plus pedometer deltas
/// when the live peak is stale. Never logs samples or positions.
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
    private var pendingStep = false
    private var lastLiveStepUptime: TimeInterval = 0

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

        let pedometerOK = CMPedometer.isStepCountingAvailable()
        let motionOK = motion.isDeviceMotionAvailable
        if !pedometerOK && !motionOK {
            return .unavailable
        }

        if pedometerOK {
            switch CMPedometer.authorizationStatus() {
            case .denied, .restricted:
                return .denied
            default:
                break
            }
        }

        lock.lock()
        lastStepCount = nil
        pendingMeters = 0
        pendingStep = false
        lastLiveStepUptime = 0
        lock.unlock()

        running = true

        if pedometerOK {
            let ped = CMPedometer()
            pedometer = ped
            ped.startUpdates(from: Date()) { [weak self] data, error in
                self?.handlePedometer(data: data, error: error)
            }
        }

        if motionOK {
            motion.deviceMotionUpdateInterval = 1.0 / 30.0
            motion.startDeviceMotionUpdates(using: .xArbitraryZVertical, to: queue) { [weak self] data, _ in
                self?.handleMotion(data)
            }
        }

        if pedometerOK, CMPedometer.authorizationStatus() == .denied {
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
        pendingStep = false
        lock.unlock()
        running = false
    }

    /// Drain queued displacement. Never logs samples.
    func consume() -> (meters: Float, heading: Float, stepped: Bool) {
        lock.lock()
        let meters = pendingMeters
        pendingMeters = 0
        let yaw = heading
        let stepped = pendingStep
        pendingStep = false
        lock.unlock()
        return (meters, yaw, stepped)
    }

    private func handleMotion(_ data: CMDeviceMotion?) {
        guard let data else { return }
        let rm = data.attitude.rotationMatrix
        let hx = Float(-rm.m13)
        let hz = Float(-rm.m23)
        let horiz = sqrt(hx * hx + hz * hz)

        let a = data.userAcceleration
        let mag = sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
        let now = ProcessInfo.processInfo.systemUptime

        lock.lock()
        if horiz > 0.12 {
            heading = atan2(hx, hz)
        }
        if mag > 0.18, now - lastLiveStepUptime > 0.32 {
            lastLiveStepUptime = now
            pendingMeters += 0.62 * sensitivity
            pendingStep = true
        }
        lock.unlock()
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
        let now = ProcessInfo.processInfo.systemUptime
        lock.lock()
        if let last = lastStepCount {
            let delta = max(0, steps - last)
            if delta > 0, now - lastLiveStepUptime > 0.35 {
                pendingMeters += Float(delta) * 0.62 * sensitivity
                pendingStep = true
                lastLiveStepUptime = now
            }
        }
        lastStepCount = steps
        lock.unlock()
    }
}
