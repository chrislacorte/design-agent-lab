import Foundation
import SwiftData

enum GardenItemType: String, Codable, CaseIterable, Identifiable {
    case grass
    case flower
    case bush
    case tree
    case stone
    case fountain

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .grass: return "Gras"
        case .flower: return "Blume"
        case .bush: return "Busch"
        case .tree: return "Baum"
        case .stone: return "Stein"
        case .fountain: return "Brunnen"
        }
    }

    var systemImage: String {
        switch self {
        case .grass: return "leaf"
        case .flower: return "camera.macro"
        case .bush: return "tree.fill"
        case .tree: return "tree"
        case .stone: return "circle.hexagongrid.fill"
        case .fountain: return "drop.fill"
        }
    }

    var pointCost: Int {
        switch self {
        case .grass: return 5
        case .flower: return 10
        case .bush: return 25
        case .tree: return 50
        case .stone: return 15
        case .fountain: return 100
        }
    }

    var tintHex: String {
        switch self {
        case .grass: return "#34C759"
        case .flower: return "#FF2D55"
        case .bush: return "#248A3D"
        case .tree: return "#5856D6"
        case .stone: return "#8E8E93"
        case .fountain: return "#007AFF"
        }
    }
}

@Model
final class GardenItem {
    var id: UUID
    var itemTypeRaw: String
    var gridX: Int
    var gridY: Int
    var unlockedAt: Date
    var pointsSpent: Int

    var itemType: GardenItemType {
        get { GardenItemType(rawValue: itemTypeRaw) ?? .grass }
        set { itemTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        itemType: GardenItemType,
        gridX: Int,
        gridY: Int,
        unlockedAt: Date = Date(),
        pointsSpent: Int
    ) {
        self.id = id
        self.itemTypeRaw = itemType.rawValue
        self.gridX = gridX
        self.gridY = gridY
        self.unlockedAt = unlockedAt
        self.pointsSpent = pointsSpent
    }
}
