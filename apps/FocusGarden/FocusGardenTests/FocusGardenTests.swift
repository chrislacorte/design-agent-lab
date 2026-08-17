import XCTest
@testable import FocusGarden

final class PointsCalculatorTests: XCTestCase {
    func testPointsFor25Minutes() {
        XCTAssertEqual(PointsCalculator.pointsForCompletedSession(actualSeconds: 25 * 60), 25)
    }

    func testPointsForPartialMinuteIgnored() {
        XCTAssertEqual(PointsCalculator.pointsForCompletedSession(actualSeconds: 90), 1)
    }

    func testZeroPointsForZeroSeconds() {
        XCTAssertEqual(PointsCalculator.pointsForCompletedSession(actualSeconds: 0), 0)
    }

    func testCanAffordGardenItem() {
        XCTAssertTrue(PointsCalculator.canAfford(item: .flower, availablePoints: 10))
        XCTAssertFalse(PointsCalculator.canAfford(item: .fountain, availablePoints: 50))
    }
}

final class TimeFormattingTests: XCTestCase {
    func testFormatDurationHours() {
        XCTAssertEqual(TimeFormatting.formatDuration(seconds: 3600 + 35 * 60), "1h 35m")
    }

    func testFormatCountdown() {
        XCTAssertEqual(TimeFormatting.formatCountdown(seconds: 125), "02:05")
    }
}

final class GardenItemTypeTests: XCTestCase {
    func testItemCosts() {
        XCTAssertEqual(GardenItemType.grass.pointCost, 5)
        XCTAssertEqual(GardenItemType.fountain.pointCost, 100)
    }
}
