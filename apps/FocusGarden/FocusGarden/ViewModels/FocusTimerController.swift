import Foundation
import SwiftUI
import SwiftData

enum TimerPreset: Int, CaseIterable, Identifiable {
    case twentyFive = 25
    case sixty = 60
    case custom = -1

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .twentyFive: return "25"
        case .sixty: return "60"
        case .custom: return "Individuell"
        }
    }
}

enum FocusTimerState: Equatable {
    case idle
    case running
    case paused
    case completed
}

@MainActor
@Observable
final class FocusTimerController {
    var minutes: Int = 25
    var remainingSeconds: Int = 25 * 60
    var state: FocusTimerState = .idle
    var selectedPreset: TimerPreset = .twentyFive
    var lastEarnedPoints: Int = 0
    var showCompletionBanner: Bool = false

    private var timer: Timer?
    private var sessionStartDate: Date?

    let minMinutes = 5
    let maxMinutes = 120
    let stepMinutes = 5

    var progress: Double {
        let total = max(1, minutes * 60)
        return 1.0 - (Double(remainingSeconds) / Double(total))
    }

    func setMinutes(_ value: Int) {
        let clamped = min(maxMinutes, max(minMinutes, (value / stepMinutes) * stepMinutes))
        guard state == .idle || state == .completed else { return }
        minutes = clamped
        remainingSeconds = clamped * 60
        selectedPreset = (clamped == 25) ? .twentyFive : (clamped == 60 ? .sixty : .custom)
    }

    func applyPreset(_ preset: TimerPreset) {
        selectedPreset = preset
        switch preset {
        case .twentyFive: setMinutes(25)
        case .sixty: setMinutes(60)
        case .custom: break
        }
    }

    func start() {
        guard state == .idle || state == .completed || state == .paused else { return }
        if state != .paused {
            remainingSeconds = minutes * 60
            sessionStartDate = Date()
        }
        state = .running
        startTimer()
    }

    func pause() {
        guard state == .running else { return }
        state = .paused
        timer?.invalidate()
        timer = nil
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        state = .idle
        remainingSeconds = minutes * 60
        sessionStartDate = nil
        lastEarnedPoints = 0
        showCompletionBanner = false
    }

    func completeSession(
        project: Project,
        category: Category?,
        modelContext: ModelContext,
        settings: AppSettings
    ) {
        timer?.invalidate()
        timer = nil

        let actualSeconds = minutes * 60
        let points = PointsCalculator.pointsForCompletedSession(actualSeconds: actualSeconds)

        let session = FocusSession(
            plannedSeconds: minutes * 60,
            actualSeconds: actualSeconds,
            startedAt: sessionStartDate ?? Date(),
            completedAt: Date(),
            pointsEarned: points,
            wasCompleted: true,
            project: project,
            category: category
        )
        modelContext.insert(session)

        settings.availablePoints += points
        settings.totalPointsEarned += points
        lastEarnedPoints = points
        showCompletionBanner = true
        state = .completed

        try? modelContext.save()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard state == .running else { return }
        if remainingSeconds > 0 {
            remainingSeconds -= 1
        }
        if remainingSeconds <= 0 {
            state = .completed
            timer?.invalidate()
            timer = nil
        }
    }
}
