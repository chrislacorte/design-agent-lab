import SwiftUI
import SwiftData

struct FocusTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.sortOrder) private var projects: [Project]
    @Query private var settingsList: [AppSettings]

    @State private var controller = FocusTimerController()
    @State private var selectedProjectID: UUID?
    @State private var selectedCategoryID: UUID?

    private var selectedProject: Project? {
        projects.first { $0.id == selectedProjectID }
    }

    private var selectedCategory: Category? {
        selectedProject?.categories.first { $0.id == selectedCategoryID }
    }

    private var settings: AppSettings? {
        settingsList.first
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                header
                pickers
                CircularTimerView(
                    controller: controller,
                    isInteractive: controller.state == .idle || controller.state == .completed
                )

                presetButtons
                actionButtons

                if controller.showCompletionBanner {
                    completionBanner
                }
            }
            .padding(AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundGradient)
        .onAppear {
            ensureSettings()
            ensureSeedData()
            if selectedProjectID == nil {
                selectedProjectID = projects.first?.id
            }
            syncCategorySelection()
        }
        .onChange(of: controller.state) { _, newState in
            if newState == .completed && controller.lastEarnedPoints == 0 {
                finalizeCompletedSession()
            }
        }
        .onChange(of: selectedProjectID) { _, _ in
            syncCategorySelection()
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Fokus")
                    .font(.appLargeTitle)
                Text("Sammle Punkte für deinen Garten")
                    .font(.appCaption)
                    .foregroundStyle(.appTextSecondary)
            }
            Spacer()
            Label("\(settings?.availablePoints ?? 0) Punkte", systemImage: "leaf.fill")
                .font(.appCaption)
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, AppSpacing.sm)
                .glassPanel(cornerRadius: AppRadius.md)
        }
    }

    private var pickers: some View {
        GlassStyles.glassContainer {
            HStack(spacing: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Projekt")
                        .font(.appCaption)
                        .foregroundStyle(.appTextSecondary)
                    Picker("Projekt", selection: $selectedProjectID) {
                        ForEach(projects) { project in
                            Text(project.name).tag(Optional(project.id))
                        }
                    }
                    .labelsHidden()
                }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("Kategorie")
                        .font(.appCaption)
                        .foregroundStyle(.appTextSecondary)
                    Picker("Kategorie", selection: $selectedCategoryID) {
                        Text("Keine").tag(Optional<UUID>.none)
                        ForEach(selectedProject?.categories.sorted(by: { $0.sortOrder < $1.sortOrder }) ?? []) { category in
                            Text("#\(category.name)").tag(Optional(category.id))
                        }
                    }
                    .labelsHidden()
                    .disabled(selectedProject == nil)
                }
            }
            .padding(AppSpacing.lg)
            .glassPanel()
        }
    }

    private var presetButtons: some View {
        HStack(spacing: AppSpacing.md) {
            ForEach(TimerPreset.allCases) { preset in
                Button(preset.label) {
                    controller.applyPreset(preset)
                }
                .buttonStyle(GlassButtonStyle(prominent: controller.selectedPreset == preset))
            }
        }
    }

    @ViewBuilder
    private var actionButtons: some View {
        switch controller.state {
        case .idle, .completed:
            Button("Fokus starten") {
                controller.showCompletionBanner = false
                controller.start()
            }
            .buttonStyle(GlassButtonStyle(prominent: true))
            .disabled(projects.isEmpty)

        case .running:
            HStack(spacing: AppSpacing.md) {
                Button("Pause") { controller.pause() }
                    .buttonStyle(GlassButtonStyle())
                Button("Abbrechen", role: .destructive) { controller.cancel() }
                    .buttonStyle(GlassButtonStyle())
            }

        case .paused:
            HStack(spacing: AppSpacing.md) {
                Button("Fortsetzen") { controller.start() }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                Button("Abbrechen", role: .destructive) { controller.cancel() }
                    .buttonStyle(GlassButtonStyle())
            }
        }
    }

    private var completionBanner: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("Session abgeschlossen!")
                .font(.appTitle)
            Text("+\(controller.lastEarnedPoints) Punkte für deinen Garten")
                .foregroundStyle(.appTextSecondary)
            Button("Neue Session") {
                controller.cancel()
            }
            .buttonStyle(GlassButtonStyle(prominent: true))
        }
        .padding(AppSpacing.lg)
        .glassPanel()
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color.appBackground, Color.appAccent.opacity(0.08), Color.green.opacity(0.06)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func finalizeCompletedSession() {
        guard let project = selectedProject, let settings else {
            controller.cancel()
            return
        }
        controller.completeSession(
            project: project,
            category: selectedCategory,
            modelContext: modelContext,
            settings: settings
        )
    }

    private func syncCategorySelection() {
        guard let category = selectedCategory else { return }
        if category.project?.id != selectedProject?.id {
            selectedCategoryID = nil
        }
    }

    private func ensureSettings() {
        guard settingsList.isEmpty else { return }
        modelContext.insert(AppSettings())
        try? modelContext.save()
    }

    private func ensureSeedData() {
        guard projects.isEmpty else { return }
        let demo = Project(name: "Mein Projekt", colorHex: "#34C759", sortOrder: 0)
        let design = Category(name: "Design", sortOrder: 0, project: demo)
        let dev = Category(name: "Entwicklung", sortOrder: 1, project: demo)
        demo.categories = [design, dev]
        modelContext.insert(demo)
        try? modelContext.save()
        selectedProjectID = demo.id
    }
}

#Preview {
    FocusTabView()
        .modelContainer(for: [Project.self, Category.self, FocusSession.self, GardenItem.self, AppSettings.self], inMemory: true)
}
