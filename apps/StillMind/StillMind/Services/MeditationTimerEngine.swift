import Foundation

/// Pure timer logic — testable without `Timer`.
struct MeditationTimerEngine: Equatable {
    enum Phase: Equatable {
        case idle
        case running
        case paused
        case completed
    }

    let totalSeconds: Int
    private(set) var remainingSeconds: Int
    private(set) var phase: Phase

    init(durationMinutes: Int) {
        let seconds = max(1, durationMinutes * 60)
        self.totalSeconds = seconds
        self.remainingSeconds = seconds
        self.phase = .idle
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(totalSeconds))
    }

    var formattedRemaining: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    mutating func start() {
        guard phase == .idle || phase == .paused else { return }
        phase = .running
    }

    mutating func pause() {
        guard phase == .running else { return }
        phase = .paused
    }

    mutating func reset() {
        remainingSeconds = totalSeconds
        phase = .idle
    }

    /// Advances one second. Returns `true` when session completes.
    mutating func tick() -> Bool {
        guard phase == .running else { return false }
        guard remainingSeconds > 0 else { return false }

        remainingSeconds -= 1
        if remainingSeconds == 0 {
            phase = .completed
            return true
        }
        return false
    }

    mutating func acknowledgeCompletion() {
        guard phase == .completed else { return }
        phase = .idle
        remainingSeconds = totalSeconds
    }
}
