import SwiftUI

@main
struct CloverPlanetApp: App {
    @State private var session = GameSession()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(session: session)
                .statusBarHidden(true)
        }
        .onChange(of: scenePhase) { _, phase in
            session.handleScenePhase(phase)
        }
    }
}
