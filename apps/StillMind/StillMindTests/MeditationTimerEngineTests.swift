import XCTest
@testable import StillMind

final class MeditationTimerEngineTests: XCTestCase {
    func testInitialState() {
        var engine = MeditationTimerEngine(durationMinutes: 5)
        XCTAssertEqual(engine.formattedRemaining, "05:00")
        XCTAssertEqual(engine.progress, 0, accuracy: 0.001)
        XCTAssertEqual(engine.phase, .idle)
    }

    func testTickCountsDown() {
        var engine = MeditationTimerEngine(durationMinutes: 1)
        engine.start()
        XCTAssertTrue(engine.tick())
        XCTAssertEqual(engine.formattedRemaining, "00:59")
    }

    func testCompletesAtZero() {
        var engine = MeditationTimerEngine(durationMinutes: 0) // 1 second minimum
        engine.start()
        _ = engine.tick()
        XCTAssertEqual(engine.phase, .completed)
        XCTAssertTrue(engine.tick() == false)
    }

    func testPauseStopsTick() {
        var engine = MeditationTimerEngine(durationMinutes: 5)
        engine.start()
        engine.pause()
        XCTAssertFalse(engine.tick())
        XCTAssertEqual(engine.formattedRemaining, "05:00")
    }

    func testResetReturnsToStart() {
        var engine = MeditationTimerEngine(durationMinutes: 5)
        engine.start()
        _ = engine.tick()
        engine.reset()
        XCTAssertEqual(engine.formattedRemaining, "05:00")
        XCTAssertEqual(engine.phase, .idle)
    }

    func testProgressIncreases() {
        var engine = MeditationTimerEngine(durationMinutes: 2)
        engine.start()
        _ = engine.tick()
        _ = engine.tick()
        XCTAssertGreaterThan(engine.progress, 0)
    }
}
