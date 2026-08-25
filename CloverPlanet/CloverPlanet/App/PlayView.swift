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

            if session.isMagnifying, session.specimen == nil {
                MagnifierLensView(kind: session.focusedClover?.kind)
                    .offset(y: -36)
                    .transition(.scale.combined(with: .opacity))
            }

            VStack {
                HStack(alignment: .top) {
                    pouchButton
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

                if session.specimen == nil, session.isMagnifying, let focused = session.focusedClover {
                    Text(focused.kind.title)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(cream)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(pill.opacity(0.78)))
                        .padding(.bottom, 8)
                }

                HStack(alignment: .bottom) {
                    VirtualJoystick { value in
                        session.joystick = value
                    }
                    Spacer()
                    VStack(spacing: 12) {
                        if session.pickAvailable, session.specimen == nil {
                            HStack(spacing: 10) {
                                if session.nearbyInspectCount > 1 {
                                    Button {
                                        session.requestCycleInspect()
                                    } label: {
                                        Text("Next")
                                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            .foregroundStyle(cream)
                                            .frame(minWidth: 64, minHeight: 44)
                                            .background(Capsule().fill(pill.opacity(0.82)))
                                    }
                                    .buttonStyle(.plain)
                                }
                                Button {
                                    world.collectFocused()
                                } label: {
                                    Text("Keep")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                        .foregroundStyle(cream)
                                        .frame(minWidth: 72, minHeight: 44)
                                        .padding(.horizontal, 8)
                                        .background(Capsule().fill(pill.opacity(0.82)))
                                }
                                .buttonStyle(.plain)
                            }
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
            .animation(.easeInOut(duration: 0.2), value: session.focusedClover?.id)
            .animation(.easeInOut(duration: 0.22), value: session.isMagnifying)

            if let moment = session.specimen {
                SpecimenOverlay(moment: moment)
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: session.specimen?.id)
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
        .sheet(isPresented: $session.showCollection, onDismiss: {
            session.closeCollection()
        }) {
            CollectionSheet(session: session)
        }
    }

    private var pouchButton: some View {
        Button {
            session.openCollection()
        } label: {
            ZStack(alignment: .topTrailing) {
                SackGlyph()
                    .frame(width: 28, height: 28)
                    .padding(10)
                    .background(Circle().fill(pill.opacity(0.72)))
                if session.totalCollected > 0 {
                    Text("\(session.totalCollected)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(pill)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(cream))
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Rucksack")
        .accessibilityValue("\(session.totalCollected) kept")
    }
}
