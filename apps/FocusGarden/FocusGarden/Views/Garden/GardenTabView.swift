import SwiftUI
import SwiftData

struct GardenTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var gardenItems: [GardenItem]
    @Query private var settingsList: [AppSettings]

    @State private var selectedShopItem: GardenItemType = .flower
    @State private var statusMessage: String?

    private let columns = 8
    private let rows = 6

    private var settings: AppSettings? {
        settingsList.first
    }

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            header
            shopBar
            gardenGrid
            if let statusMessage {
                Text(statusMessage)
                    .font(.appCaption)
                    .foregroundStyle(.appTextSecondary)
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [Color.appBackground, Color.gardenGrass.opacity(0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .onAppear { ensureSettings() }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Garten")
                    .font(.appLargeTitle)
                Text("Gestalte deinen Fokus-Garten")
                    .font(.appCaption)
                    .foregroundStyle(.appTextSecondary)
            }
            Spacer()
            Label("\(settings?.availablePoints ?? 0) Punkte", systemImage: "sparkles")
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .glassPanel(cornerRadius: AppRadius.md)
        }
    }

    private var shopBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            GlassStyles.glassContainer {
                HStack(spacing: AppSpacing.md) {
                    ForEach(GardenItemType.allCases) { item in
                        Button {
                            selectedShopItem = item
                        } label: {
                            VStack(spacing: AppSpacing.xs) {
                                Image(systemName: item.systemImage)
                                    .font(.title2)
                                    .foregroundStyle(Color(hex: item.tintHex))
                                Text(item.displayName)
                                    .font(.appCaption)
                                Text("\(item.pointCost) P")
                                    .font(.caption2)
                                    .foregroundStyle(.appTextSecondary)
                            }
                            .padding(AppSpacing.md)
                            .background(
                                selectedShopItem == item ? Color.appAccent.opacity(0.15) : Color.clear,
                                in: RoundedRectangle(cornerRadius: AppRadius.md)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(AppSpacing.md)
            }
        }
    }

    private var gardenGrid: some View {
        GlassStyles.glassContainer {
            VStack(spacing: AppSpacing.sm) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: AppSpacing.sm) {
                        ForEach(0..<columns, id: \.self) { column in
                            gardenTile(x: column, y: row)
                        }
                    }
                }
            }
            .padding(AppSpacing.lg)
            .glassPanel()
        }
    }

    @ViewBuilder
    private func gardenTile(x: Int, y: Int) -> some View {
        let existing = gardenItems.first { $0.gridX == x && $0.gridY == y }
        Button {
            placeItem(atX: x, y: y, existing: existing)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                    .fill(existing == nil ? Color.gardenSoil.opacity(0.35) : Color.gardenGrass.opacity(0.25))
                    .frame(width: 56, height: 56)
                if let existing {
                    Image(systemName: existing.itemType.systemImage)
                        .font(.title2)
                        .foregroundStyle(Color(hex: existing.itemType.tintHex))
                } else {
                    Image(systemName: "plus")
                        .font(.caption)
                        .foregroundStyle(.appTextSecondary)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(existing != nil)
    }

    private func placeItem(atX x: Int, y: Int, existing: GardenItem?) {
        guard let settings else { return }
        guard existing == nil else { return }
        let cost = selectedShopItem.pointCost
        guard let settings, PointsCalculator.canAfford(item: selectedShopItem, availablePoints: settings.availablePoints) else {
            statusMessage = "Nicht genug Punkte für \(selectedShopItem.displayName)."
            return
        }

        let item = GardenItem(itemType: selectedShopItem, gridX: x, gridY: y, pointsSpent: cost)
        settings.availablePoints -= cost
        modelContext.insert(item)
        try? modelContext.save()
        statusMessage = "\(selectedShopItem.displayName) platziert (−\(cost) Punkte)."
    }

    private func ensureSettings() {
        guard settingsList.isEmpty else { return }
        let settings = AppSettings()
        modelContext.insert(settings)
        try? modelContext.save()
    }
}

#Preview {
    GardenTabView()
        .modelContainer(for: [GardenItem.self, AppSettings.self], inMemory: true)
}
