import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            FocusTabView()
                .tabItem {
                    Label("Fokus", systemImage: "timer")
                }

            GardenTabView()
                .tabItem {
                    Label("Garten", systemImage: "leaf.fill")
                }

            ProjectsTabView()
                .tabItem {
                    Label("Projekte", systemImage: "folder.fill")
                }
        }
        .frame(minWidth: 900, minHeight: 640)
    }
}

#Preview {
    MainTabView()
}
