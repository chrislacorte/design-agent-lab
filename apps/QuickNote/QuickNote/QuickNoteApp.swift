import SwiftUI

@main
struct QuickNoteApp: App {
    @StateObject private var viewModel = QuickNoteViewModel()

    var body: some Scene {
        MenuBarExtra("QuickNote", systemImage: "note.text") {
            ContentView(viewModel: viewModel)
        }
        .menuBarExtraStyle(.window)
    }
}
