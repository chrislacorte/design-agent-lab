import Foundation
import Combine

enum MeditationTimerState: Equatable {
    case idle
    case running
    case paused
    case completed
}

@MainActor
final class MeditationViewModel: ObservableObject {
    @Published private(set) var remainingText = "05:00"
    @Published private(set) var progress: Double = 0
    @Published private(set) var state: MeditationTimerState = .idle
    @Published private(set) var completedSessions: Int = 0
    @Published var selectedDurationMinutes: Int {
        didSet {
            guard state == .idle || state == .completed else { return }
            rebuildEngine(minutes: selectedDurationMinutes)
        }
    }

    private var engine: MeditationTimerEngine
    private let sessionStore: SessionStore
    private var timerCancellable: AnyCancellable?

    init(sessionStore: SessionStore = SessionStore()) {
        self.sessionStore = sessionStore
        let minutes = sessionStore.lastDurationMinutes
        self.selectedDurationMinutes = minutes
        self.engine = MeditationTimerEngine(durationMinutes: minutes)
        self.completedSessions = sessionStore.completedSessionCount
        syncFromEngine()
    }

    var canStart: Bool {
        state == .idle || state == .paused || state == .completed
    }

    var canPause: Bool {
        state == .running
    }

    var canReset: Bool {
        state != .idle
    }

    var startButtonTitle: String {
        switch state {
        case .idle, .completed:
            return "Starten"
        case .paused:
            return "Fortsetzen"
        case .running:
            return "Läuft"
        }
    }

    func startOrResume() {
        if state == .completed {
            acknowledgeCompletion()
        }
        engine.start()
        syncFromEngine()
        startTicking()
    }

    func pause() {
        engine.pause()
        syncFromEngine()
        stopTicking()
    }

    func reset() {
        stopTicking()
        engine.reset()
        syncFromEngine()
    }

    func acknowledgeCompletion() {
        engine.acknowledgeCompletion()
        syncFromEngine()
        stopTicking()
    }

    private func rebuildEngine(minutes: Int) {
        stopTicking()
        engine = MeditationTimerEngine(durationMinutes: minutes)
        syncFromEngine()
    }

    private func startTicking() {
        stopTicking()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.handleTick()
            }
    }

    private func stopTicking() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func handleTick() {
        let finished = engine.tick()
        syncFromEngine()
        if finished {
            sessionStore.recordCompletion(durationMinutes: selectedDurationMinutes)
            completedSessions = sessionStore.completedSessionCount
            stopTicking()
        }
    }

    private func syncFromEngine() {
        remainingText = engine.formattedRemaining
        progress = engine.progress
        switch engine.phase {
        case .idle:
            state = .idle
        case .running:
            state = .running
        case .paused:
            state = .paused
        case .completed:
            state = .completed
        }
    }
}
