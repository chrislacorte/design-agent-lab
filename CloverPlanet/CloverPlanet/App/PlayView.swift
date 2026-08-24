import SwiftUI

struct PlayView: View {
    @Bindable var session: GameSession
    @State private var world = PlanetWorld()

    private let cream = Color(red: 0.95, green: 0.90, blue: 0.82)
    private let pill = Color(red: 0.12, green: 0.18, blue: 0.12)

    var body: some View {
        ZStack {
            PlanetARView(world: world)
                .ignoresSafeArea()

            VStack {
                HStack(alignment: .top) {
                    Spacer()
                    if let status = session.walkStatusText {
                        Text(status)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(cream)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(pill.opacity(0.72)))
                    }
                    Button {
                        session.openSettings()
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(cream)
                            .frame(width: 48, height: 48)
                            .background(Circle().fill(pill.opacity(0.72)))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Settings")
                }
                .padding(.top, 10)
                .padding(.horizontal, 16)

                Spacer()

                if let moment = session.foundMoment {
                    Text(moment.caption)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(cream)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(pill.opacity(0.78)))
                        .padding(.bottom, 12)
                        .transition(.opacity)
                }

                HStack(alignment: .bottom) {
                    VirtualJoystick { value in
                        session.joystick = value
                    }
                    Spacer()
                    VStack(spacing: 14) {
                        if session.pickAvailable {
                            Button {
                                world.pickIfAvailable()
                            } label: {
                                Text("Pick")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundStyle(cream)
                                    .frame(minWidth: 72, minHeight: 44)
                                    .padding(.horizontal, 8)
                                    .background(Capsule().fill(pill.opacity(0.82)))
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity.combined(with: .scale))
                        }
                        MagnifierButton(isActive: session.isMagnifying) { held in
                            session.isMagnifying = held
                        }
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 18)
            }
            .animation(.easeInOut(duration: 0.2), value: session.pickAvailable)
            .animation(.easeInOut(duration: 0.25), value: session.foundMoment?.id)
        }
        .onAppear {
            world.bind(session: session)
            session.resumeWalkIfNeeded()
        }
        .onDisappear {
            world.detach()
            session.joystick = .zero
            session.isMagnifying = false
        }
        .sheet(isPresented: $session.showSettings, onDismiss: {
            session.closeSettings()
        }) {
            SettingsSheet(session: session)
        }
    }
}
