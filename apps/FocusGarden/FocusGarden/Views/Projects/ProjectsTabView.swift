import SwiftUI
import SwiftData

struct ProjectsTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Project.sortOrder) private var projects: [Project]

    @State private var editingProject: Project?
    @State private var newProjectName = ""
    @State private var showNewProjectSheet = false
    @State private var categoryProject: Project?
    @State private var newCategoryName = ""

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Projekte")
                        .font(.appLargeTitle)
                    Text("Zeitübersicht und Kategorien")
                        .font(.appCaption)
                        .foregroundStyle(.appTextSecondary)
                }
                Spacer()
                Button {
                    showNewProjectSheet = true
                } label: {
                    Label("Neues Projekt", systemImage: "plus")
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
            }

            if projects.isEmpty {
                ContentUnavailableView(
                    "Noch keine Projekte",
                    systemImage: "folder",
                    description: Text("Lege dein erstes Projekt an, um Fokus-Sessions zuzuordnen.")
                )
            } else {
                List {
                    ForEach(projects) { project in
                        projectRow(project)
                    }
                    .onMove(perform: moveProjects)
                    .onDelete(perform: deleteProjects)
                }
                .listStyle(.inset)
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $showNewProjectSheet) {
            newProjectSheet
        }
        .sheet(item: $categoryProject) { project in
            categorySheet(for: project)
        }
    }

    @ViewBuilder
    private func projectRow(_ project: Project) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                Circle()
                    .fill(Color(hex: project.colorHex))
                    .frame(width: 12, height: 12)
                TextField("Projektname", text: binding(for: project))
                    .font(.appTitle)
                Spacer()
                Text(TimeFormatting.formatDuration(seconds: project.totalTrackedSeconds))
                    .font(.appBody)
                    .foregroundStyle(.appTextSecondary)
            }

            HStack {
                Label("\(project.sessions.count) Sessions", systemImage: "clock")
                    .font(.appCaption)
                    .foregroundStyle(.appTextSecondary)
                Spacer()
                Button("Kategorien") {
                    categoryProject = project
                }
                .buttonStyle(GlassButtonStyle())
            }

            if !project.categories.isEmpty {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    ForEach(categoryBreakdown(for: project), id: \.name) { item in
                        HStack {
                            Text("#\(item.name)")
                                .font(.appCaption)
                            Spacer()
                            Text(TimeFormatting.formatDuration(seconds: item.seconds))
                                .font(.appCaption)
                                .foregroundStyle(.appTextSecondary)
                        }
                    }
                }
                .padding(.leading, AppSpacing.lg)
            }
        }
        .padding(.vertical, AppSpacing.sm)
    }

    private var newProjectSheet: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Neues Projekt")
                .font(.appTitle)
            TextField("Name", text: $newProjectName)
                .textFieldStyle(.roundedBorder)
            HStack {
                Spacer()
                Button("Abbrechen") { showNewProjectSheet = false }
                    .buttonStyle(GlassButtonStyle())
                Button("Anlegen") {
                    addProject()
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
                .disabled(newProjectName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(AppSpacing.xl)
        .frame(width: 360)
    }

    private func categorySheet(for project: Project) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Kategorien — \(project.name)")
                .font(.appTitle)

            List {
                ForEach(project.categories.sorted(by: { $0.sortOrder < $1.sortOrder })) { category in
                    TextField("Kategorie", text: binding(for: category))
                }
                .onDelete { offsets in
                    deleteCategories(at: offsets, in: project)
                }
            }
            .frame(minHeight: 180)

            HStack {
                TextField("Neue Kategorie", text: $newCategoryName)
                    .textFieldStyle(.roundedBorder)
                Button("Hinzufügen") {
                    addCategory(to: project)
                }
                .buttonStyle(GlassButtonStyle(prominent: true))
                .disabled(newCategoryName.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            Button("Fertig") { categoryProject = nil }
                .buttonStyle(GlassButtonStyle(prominent: true))
        }
        .padding(AppSpacing.xl)
        .frame(width: 420, height: 420)
    }

    private func binding(for project: Project) -> Binding<String> {
        Binding(
            get: { project.name },
            set: { project.name = $0; try? modelContext.save() }
        )
    }

    private func binding(for category: Category) -> Binding<String> {
        Binding(
            get: { category.name },
            set: { category.name = $0; try? modelContext.save() }
        )
    }

    private func addProject() {
        let name = newProjectName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let project = Project(name: name, colorHex: "#5856D6", sortOrder: projects.count)
        modelContext.insert(project)
        try? modelContext.save()
        newProjectName = ""
        showNewProjectSheet = false
    }

    private func addCategory(to project: Project) {
        let name = newCategoryName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        let category = Category(name: name, sortOrder: project.categories.count, project: project)
        modelContext.insert(category)
        project.categories.append(category)
        try? modelContext.save()
        newCategoryName = ""
    }

    private func moveProjects(from source: IndexSet, to destination: Int) {
        var ordered = projects
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, project) in ordered.enumerated() {
            project.sortOrder = index
        }
        try? modelContext.save()
    }

    private func deleteProjects(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(projects[index])
        }
        try? modelContext.save()
    }

    private func deleteCategories(at offsets: IndexSet, in project: Project) {
        let sorted = project.categories.sorted(by: { $0.sortOrder < $1.sortOrder })
        for index in offsets {
            modelContext.delete(sorted[index])
        }
        try? modelContext.save()
    }

    private func categoryBreakdown(for project: Project) -> [(name: String, seconds: Int)] {
        var map: [String: Int] = [:]
        for session in project.sessions where session.wasCompleted {
            let key = session.category?.name ?? "Ohne Kategorie"
            map[key, default: 0] += session.actualSeconds
        }
        return map.map { ($0.key, $0.value) }.sorted { $0.name < $1.name }
    }
}

#Preview {
    ProjectsTabView()
        .modelContainer(for: [Project.self, Category.self, FocusSession.self], inMemory: true)
}
