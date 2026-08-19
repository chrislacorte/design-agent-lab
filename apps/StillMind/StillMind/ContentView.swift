import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MeditationViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                MeditationBackgroundView()

                VStack(spacing: AppSpacing.xl) {
                    Spacer()

                    CircularTimerView(
                        remainingText: viewModel.remainingText,
                        progress: viewModel.progress,
                        isCompleted: viewModel.state == .completed
                    )

                    if viewModel.state == .completed {
                        Text("Nimm dir einen Moment — du hast meditiert.")
                            .font(.appBody)
                            .foregroundStyle(.appTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, AppSpacing.xl)
                    }

                    DurationPickerView(
                        selectedMinutes: $viewModel.selectedDurationMinutes,
                        isDisabled: viewModel.state == .running || viewModel.state == .paused
                    )

                    HStack(spacing: AppSpacing.lg) {
                        if viewModel.canReset {
                            Button {
                                viewModel.reset()
                            } label: {
                                Label("Zurücksetzen", systemImage: "arrow.counterclockwise")
                                    .font(.appBody)
                            }
                            .buttonStyle(.bordered)
                            .accessibilityLabel("Timer zurücksetzen")
                        }

                        if viewModel.canPause {
                            Button {
                                viewModel.pause()
                            } label: {
                                Label("Pause", systemImage: "pause.fill")
                                    .font(.appBody)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color.appAccent.opacity(0.8))
                            .accessibilityLabel("Timer pausieren")
                        }

                        Button {
                            if viewModel.state == .completed {
                                viewModel.acknowledgeCompletion()
                            }
                            viewModel.startOrResume()
                        } label: {
                            Label(viewModel.startButtonTitle, systemImage: "play.fill")
                                .font(.appBody.bold())
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.appAccent)
                        .disabled(viewModel.state == .running)
                        .accessibilityLabel(viewModel.startButtonTitle)
                    }

                    Spacer()

                    HStack(spacing: AppSpacing.sm) {
                        Image(systemName: "leaf.fill")
                            .foregroundStyle(Color.appAccent)
                        Text("\(viewModel.completedSessions) Sessions abgeschlossen")
                            .font(.appCaption)
                            .foregroundStyle(.appTextSecondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(viewModel.completedSessions) Meditationen abgeschlossen")
                }
                .padding(AppSpacing.lg)
            }
            .navigationTitle("StillMind")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MeditationBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.12, green: 0.10, blue: 0.22), Color(red: 0.08, green: 0.12, blue: 0.18)]
                : [Color(red: 0.93, green: 0.91, blue: 0.98), Color(red: 0.88, green: 0.94, blue: 0.96)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
