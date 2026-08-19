import XCTest
@testable import StillMind

final class SessionStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var store: SessionStore!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "StillMindTests")!
        defaults.removePersistentDomain(forName: "StillMindTests")
        store = SessionStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "StillMindTests")
        super.tearDown()
    }

    func testInitialCountIsZero() {
        XCTAssertEqual(store.completedSessionCount, 0)
    }

    func testDefaultDurationIsFiveMinutes() {
        XCTAssertEqual(store.lastDurationMinutes, 5)
    }

    func testRecordCompletionIncrementsCount() {
        store.recordCompletion(durationMinutes: 10)
        XCTAssertEqual(store.completedSessionCount, 1)
        XCTAssertEqual(store.lastDurationMinutes, 10)
    }

    func testResetStatistics() {
        store.recordCompletion(durationMinutes: 5)
        store.resetStatistics()
        XCTAssertEqual(store.completedSessionCount, 0)
        XCTAssertEqual(store.lastDurationMinutes, 5)
    }
}
