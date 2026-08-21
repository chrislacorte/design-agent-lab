import XCTest
@testable import TrailCanvas

final class WalkStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var store: WalkStore!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "TrailCanvasTests")!
        defaults.removePersistentDomain(forName: "TrailCanvasTests")
        store = WalkStore(defaults: defaults)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "TrailCanvasTests")
        super.tearDown()
    }

    func testSaveAndLoadSession() {
        let session = sampleSession()
        store.save(session)

        let loaded = store.loadAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.id, session.id)
        XCTAssertEqual(loaded.first?.stepCount, 120)
    }

    func testDeleteSession() {
        let session = sampleSession()
        store.save(session)
        store.delete(id: session.id)

        XCTAssertTrue(store.loadAll().isEmpty)
    }

    private func sampleSession() -> WalkSession {
        let start = Date()
        let points = [
            TrackPoint(latitude: 52.52, longitude: 13.40, altitude: 30, timestamp: start),
            TrackPoint(latitude: 52.521, longitude: 13.401, altitude: 32, timestamp: start.addingTimeInterval(60))
        ]
        return WalkSession(
            id: UUID(),
            startedAt: start,
            endedAt: start.addingTimeInterval(600),
            stepCount: 120,
            distanceMeters: 450,
            points: points
        )
    }
}
