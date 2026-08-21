import SwiftUI

@main
struct QuickNoteIOSApp: App {
    @StateObject private var viewModel = QuickNoteViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
        }
    }
}
