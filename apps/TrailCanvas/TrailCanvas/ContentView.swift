import SwiftUI

struct ContentView: View {
    @StateObject private var walkViewModel = WalkViewModel()
    @StateObject private var galleryViewModel = GalleryViewModel()

    var body: some View {
        TabView {
            WalkView(viewModel: walkViewModel, galleryViewModel: galleryViewModel)
                .tabItem {
                    Label("Spur", systemImage: "figure.walk")
                }

            GalleryView(viewModel: galleryViewModel)
                .tabItem {
                    Label("Galerie", systemImage: "sparkles")
                }
        }
        .tint(Color.appAurora)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
