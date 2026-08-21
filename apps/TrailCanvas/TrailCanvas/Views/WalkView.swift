import SwiftUI

struct WalkView: View {
    @ObservedObject var viewModel: WalkViewModel
    @ObservedObject var galleryViewModel: GalleryViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.appDeepSpace, Color.appSurface],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: AppSpacing.lg) {
                    headerCard
                    statsGrid
                    actionSection
                    Spacer(minLength: 0)
                }
                .padding(AppSpacing.lg)
            }
            .navigationTitle("Spur aufzeichnen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Standortzugriff benötigt", isPresented: $viewModel.showPermissionAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("TrailCanvas zeichnet deine Route nur während einer aktiven Session auf. Bitte erlaube Standort „Beim Verwenden der App“ in den Einstellungen.")
            }
            .navigationDestination(isPresented: previewBinding) {
                if let session = viewModel.buildSession() {
                    ArtworkPreviewView(
                        session: session,
                        galleryViewModel: galleryViewModel,
                        onDiscard: viewModel.discardPreview
                    )
                }
            }
        }
    }

    private var previewBinding: Binding<Bool> {
        Binding(
            get: { viewModel.phase == .preview && viewModel.buildSession() != nil },
            set: { isPresented in
                if !isPresented { viewModel.discardPreview() }
            }
        )
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Label("Session-Tracking", systemImage: "location.circle.fill")
                .font(.appTitle)
                .foregroundStyle(Color.appAurora)

            Text("Deine Route wird nur aktiv aufgezeichnet — nicht im Hintergrund. Nach dem Spaziergang entsteht daraus ein 3D-Kunstwerk.")
                .font(.appBody)
                .foregroundStyle(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .background(cardBackground)
    }

    private var statsGrid: some View {
        HStack(spacing: AppSpacing.md) {
            statTile(title: "Zeit", value: viewModel.formattedElapsed, icon: "timer")
            statTile(title: "Schritte", value: "\(viewModel.stepCount)", icon: "figure.walk")
            statTile(title: "Distanz", value: viewModel.formattedDistance, icon: "arrow.triangle.swap")
        }
    }

    private func statTile(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(Color.appViolet)
            Text(value)
                .font(.appTitle)
                .foregroundStyle(Color.appTextPrimary)
            Text(title)
                .font(.appCaption)
                .foregroundStyle(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.md)
        .background(cardBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }

    private var actionSection: some View {
        VStack(spacing: AppSpacing.md) {
            if viewModel.phase == .tracking {
                Button {
                    viewModel.stopWalk()
                } label: {
                    Label("Spur beenden", systemImage: "stop.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(TrailPrimaryButtonStyle(tone: .coral))
                .accessibilityLabel("Spur beenden und Kunstwerk erstellen")
            } else {
                Button {
                    viewModel.startWalk()
                } label: {
                    Label("Spaziergang starten", systemImage: "play.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(TrailPrimaryButtonStyle(tone: .aurora))
                .accessibilityLabel("Spaziergang starten")

                Button {
                    viewModel.injectDemoTrack()
                } label: {
                    Label("Demo-Spur (Simulator)", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(TrailSecondaryButtonStyle())
                .accessibilityLabel("Demo-Spur für Simulator laden")
            }

            Text("\(viewModel.pointCount) GPS-Punkte in dieser Session")
                .font(.appCaption)
                .foregroundStyle(Color.appTextSecondary)
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: AppRadius.lg)
            .fill(Color.appCard.opacity(0.92))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(Color.appBorder.opacity(0.35), lineWidth: 1)
            )
    }
}

struct TrailPrimaryButtonStyle: ButtonStyle {
    enum Tone { case aurora, coral }

    let tone: Tone

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appTitle)
            .padding(.vertical, AppSpacing.md)
            .padding(.horizontal, AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(tone == .aurora ? Color.appAurora : Color.appCoral)
                    .opacity(configuration.isPressed ? 0.75 : 1)
            )
            .foregroundStyle(Color.appDeepSpace)
    }
}

struct TrailSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appBody.weight(.semibold))
            .padding(.vertical, AppSpacing.md)
            .padding(.horizontal, AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(Color.appViolet.opacity(configuration.isPressed ? 0.5 : 0.9), lineWidth: 1.5)
            )
            .foregroundStyle(Color.appViolet)
    }
}
