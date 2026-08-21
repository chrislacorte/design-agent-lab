import SwiftUI

struct GalleryView: View {
    @ObservedObject var viewModel: GalleryViewModel
    @State private var selectedSession: WalkSession?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appDeepSpace.ignoresSafeArea()

                if viewModel.sessions.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: AppSpacing.lg) {
                            CesiumArtView(mode: .gallery(viewModel.sessions))
                                .frame(height: 280)
                                .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.lg)
                                        .stroke(Color.appBorder.opacity(0.3), lineWidth: 1)
                                )
                                .padding(.horizontal, AppSpacing.lg)

                            LazyVStack(spacing: AppSpacing.md) {
                                ForEach(viewModel.sessions) { session in
                                    sessionRow(session)
                                }
                            }
                            .padding(.horizontal, AppSpacing.lg)
                        }
                        .padding(.vertical, AppSpacing.lg)
                    }
                }
            }
            .navigationTitle("Kunstgalerie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationDestination(item: $selectedSession) { session in
                ArtworkDetailView(session: session, galleryViewModel: viewModel)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "map.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.appViolet)
            Text("Noch keine Kunstwerke")
                .font(.appTitle)
                .foregroundStyle(Color.appTextPrimary)
            Text("Starte einen Spaziergang und speichere deine Spur als leuchtendes 3D-Kunstwerk.")
                .font(.appBody)
                .foregroundStyle(Color.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.xl)
        }
    }

    private func sessionRow(_ session: WalkSession) -> some View {
        Button {
            selectedSession = session
        } label: {
            HStack(spacing: AppSpacing.md) {
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(
                        LinearGradient(
                            colors: [Color.appAurora, Color.appViolet],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: "scribble.variable")
                            .foregroundStyle(Color.appDeepSpace)
                    }

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(session.title)
                        .font(.appTitle)
                        .foregroundStyle(Color.appTextPrimary)
                    Text("\(session.stepCount) Schritte · \(Int(session.distanceMeters)) m")
                        .font(.appCaption)
                        .foregroundStyle(Color.appTextSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.appTextSecondary)
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(Color.appCard.opacity(0.92))
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(session.title), \(session.stepCount) Schritte")
    }
}

struct ArtworkDetailView: View {
    let session: WalkSession
    @ObservedObject var galleryViewModel: GalleryViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .bottom) {
            CesiumArtView(mode: .track(session))
                .ignoresSafeArea()

            VStack(spacing: AppSpacing.sm) {
                Text(session.title)
                    .font(.appTitle)
                    .foregroundStyle(.white)
                Text("\(session.stepCount) Schritte · \(Int(session.duration / 60)) Min.")
                    .font(.appCaption)
                    .foregroundStyle(.white.opacity(0.85))

                Button(role: .destructive) {
                    galleryViewModel.delete(session)
                    dismiss()
                } label: {
                    Label("Kunstwerk löschen", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(TrailSecondaryButtonStyle())
            }
            .padding(AppSpacing.lg)
            .background(Color.black.opacity(0.55))
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
