import SwiftUI

struct ArtworkPreviewView: View {
    let session: WalkSession
    @ObservedObject var galleryViewModel: GalleryViewModel
    let onDiscard: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var didSave = false

    var body: some View {
        ZStack(alignment: .bottom) {
            CesiumArtView(mode: .track(session))
                .ignoresSafeArea()

            VStack(spacing: AppSpacing.md) {
                Text(session.title)
                    .font(.appLargeTitle)
                    .foregroundStyle(Color.white)

                HStack(spacing: AppSpacing.lg) {
                    Label("\(session.stepCount) Schritte", systemImage: "figure.walk")
                    Label(String(format: "%.0f m", session.distanceMeters), systemImage: "arrow.triangle.swap")
                }
                .font(.appCaption)
                .foregroundStyle(Color.white.opacity(0.85))

                HStack(spacing: AppSpacing.md) {
                    Button("Verwerfen") {
                        onDiscard()
                        dismiss()
                    }
                    .buttonStyle(TrailSecondaryButtonStyle())

                    Button(didSave ? "Gespeichert" : "Als Kunstwerk speichern") {
                        galleryViewModel.save(session)
                        didSave = true
                    }
                    .buttonStyle(TrailPrimaryButtonStyle(tone: .aurora))
                    .disabled(didSave)
                }
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: [Color.black.opacity(0.85), Color.black.opacity(0.35), .clear],
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    onDiscard()
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityLabel("Zurück")
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
