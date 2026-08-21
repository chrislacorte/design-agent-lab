import CoreMotion
import Foundation

/// Counts steps only while a walk session is active.
final class StepCounter: ObservableObject {
    @Published private(set) var stepCount = 0
    @Published private(set) var isAvailable = CMPedometer.isStepCountingAvailable()

    private let pedometer = CMPedometer()
    private var sessionStart: Date?

    func start(from date: Date = Date()) {
        guard isAvailable else { return }
        sessionStart = date
        stepCount = 0
        pedometer.startUpdates(from: date) { [weak self] data, _ in
            guard let self, let steps = data?.numberOfSteps.intValue else { return }
            DispatchQueue.main.async {
                self.stepCount = steps
            }
        }
    }

    func stop() {
        pedometer.stopUpdates()
        sessionStart = nil
    }

    /// Simulator/demo injection only.
    func setDemoSteps(_ steps: Int) {
        stepCount = steps
    }
}
