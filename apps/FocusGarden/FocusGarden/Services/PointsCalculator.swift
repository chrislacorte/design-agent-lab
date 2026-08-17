import Foundation

enum PointsCalculator {
    /// 1 Punkt pro volle Minute bei abgeschlossener Session.
    static func pointsForCompletedSession(actualSeconds: Int) -> Int {
        max(0, actualSeconds / 60)
    }

    static func canAfford(item: GardenItemType, availablePoints: Int) -> Bool {
        availablePoints >= item.pointCost
    }
}
