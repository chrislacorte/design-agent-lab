import Foundation
import simd
import SwiftUI

@MainActor
@Observable
final class GameSession {
    var musicEnabled: Bool
    var musicVolume: Float
    var controlMode: ControlMode
    var walkSensitivity: Float
    var hasSeenIntro: Bool

    var joystick: SIMD2<Float> = .zero
    var isMagnifying = false
    var isPaused = false
    var showSettings = false
    var pickAvailable = false
    var foundMoment: FoundMoment?
    var sceneActive = true
    var motionDenied = false
    var walkHardwareAvailable = true
    var cameraYaw: Float = 0

    let music = AmbientMusicEngine()
    let walk = WalkMotionManager()

    private var findCount = 0
    private var foundClearAt: Date?

    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Keys.musicEnabled) != nil {
            musicEnabled = defaults.bool(forKey: Keys.musicEnabled)
        } else {
            musicEnabled = true
        }
        if defaults.object(forKey: Keys.musicVolume) != nil {
            musicVolume = defaults.float(forKey: Keys.musicVolume)
        } else {
            musicVolume = 0.55
        }
        if let raw = defaults.string(forKey: Keys.controlMode), let mode = ControlMode(rawValue: raw) {
            controlMode = mode
        } else {
            controlMode = .manual
        }
        if defaults.object(forKey: Keys.walkSensitivity) != nil {
            walkSensitivity = defaults.float(forKey: Keys.walkSensitivity)
        } else {
            walkSensitivity = 1.0
        }
        hasSeenIntro = defaults.bool(forKey: Keys.hasSeenIntro)

        walkHardwareAvailable = walk.isStepHardwareAvailable
        walk.setSensitivity(walkSensitivity)
        music.setVolume(musicVolume)
        music.setEnabled(musicEnabled)
    }

    func resumeWalkIfNeeded() {
        if controlMode == .walk {
            applyWalkMode(.walk)
        }
    }

    func persist() {
        let defaults = UserDefaults.standard
        defaults.set(musicEnabled, forKey: Keys.musicEnabled)
        defaults.set(musicVolume, forKey: Keys.musicVolume)
        defaults.set(controlMode.rawValue, forKey: Keys.controlMode)
        defaults.set(walkSensitivity, forKey: Keys.walkSensitivity)
        defaults.set(hasSeenIntro, forKey: Keys.hasSeenIntro)
    }

    func completeIntro() {
        hasSeenIntro = true
        persist()
    }

    func setMusicEnabled(_ on: Bool) {
        musicEnabled = on
        music.setEnabled(on)
        persist()
    }

    func setMusicVolume(_ value: Float) {
        musicVolume = min(1, max(0, value))
        music.setVolume(musicVolume)
        persist()
    }

    func setWalkSensitivity(_ value: Float) {
        walkSensitivity = min(2, max(0.5, value))
        walk.setSensitivity(walkSensitivity)
        persist()
    }

    func setControlMode(_ mode: ControlMode) {
        applyWalkMode(mode)
        persist()
    }

    func openSettings() {
        showSettings = true
        isPaused = true
        walk.stop()
    }

    func closeSettings() {
        showSettings = false
        isPaused = false
        if controlMode == .walk, sceneActive {
            _ = walk.start()
        }
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            sceneActive = true
            music.handleSceneActive(true)
            if controlMode == .walk, !isPaused {
                _ = walk.start()
            }
        default:
            sceneActive = false
            music.handleSceneActive(false)
            walk.stop()
        }
    }

    func presentFoundMoment() {
        let caption = FoundMoment.captions[findCount % FoundMoment.captions.count]
        findCount += 1
        foundMoment = FoundMoment(caption: caption)
        foundClearAt = Date().addingTimeInterval(FoundMoment.duration)
        music.playFindChime()
    }

    func tickHUD() {
        if let foundClearAt, Date() >= foundClearAt {
            foundMoment = nil
            self.foundClearAt = nil
        }
    }

    var walkStatusText: String? {
        guard controlMode == .walk else { return nil }
        if !walkHardwareAvailable {
            return PrivacyCopy.simulatorPill
        }
        return PrivacyCopy.walkingPill
    }

    private func applyWalkMode(_ mode: ControlMode) {
        if mode == .manual {
            walk.stop()
            controlMode = .manual
            return
        }

        walk.setSensitivity(walkSensitivity)
        let result = walk.start()
        switch result {
        case .running:
            motionDenied = false
            walkHardwareAvailable = true
            controlMode = .walk
        case .unavailable:
            walk.stop()
            motionDenied = false
            walkHardwareAvailable = false
            controlMode = .walk
        case .denied:
            walk.stop()
            motionDenied = true
            walkHardwareAvailable = walk.isStepHardwareAvailable
            controlMode = .manual
        }
    }

    private enum Keys {
        static let musicEnabled = "musicEnabled"
        static let musicVolume = "musicVolume"
        static let controlMode = "controlMode"
        static let walkSensitivity = "walkSensitivity"
        static let hasSeenIntro = "hasSeenIntro"
    }
}
