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
    var threeLeafCount: Int
    var fourLeafCount: Int
    var recentKinds: [CloverKind]

    var joystick: SIMD2<Float> = .zero
    var isMagnifying = false
    var isPaused = false
    var showSettings = false
    var showCollection = false
    var pickAvailable = false
    var nearbyInspectCount = 0
    var focusedClover: FocusedClover?
    var specimen: SpecimenMoment?
    var sceneActive = true
    var motionDenied = false
    var walkHardwareAvailable = true
    var cameraYaw: Float = 0
    var cycleInspectRequested = false
    var feltStep = false

    let music = AmbientMusicEngine()
    let walk = WalkMotionManager()

    private var fourFindCount = 0
    private var threeFindCount = 0
    private var specimenClearAt: Date?
    private var stepClearAt: Date?

    var totalCollected: Int { threeLeafCount + fourLeafCount }
    var isShowingSpecimen: Bool { specimen != nil }
    var movementLocked: Bool { isPaused || isShowingSpecimen }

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
        threeLeafCount = defaults.integer(forKey: Keys.threeLeafCount)
        fourLeafCount = defaults.integer(forKey: Keys.fourLeafCount)
        if let rawKinds = defaults.array(forKey: Keys.recentCloverKinds) as? [String] {
            recentKinds = rawKinds.compactMap(CloverKind.init(rawValue:))
        } else {
            recentKinds = []
        }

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
        defaults.set(threeLeafCount, forKey: Keys.threeLeafCount)
        defaults.set(fourLeafCount, forKey: Keys.fourLeafCount)
        defaults.set(recentKinds.map(\.rawValue), forKey: Keys.recentCloverKinds)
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
        isPaused = showCollection
        if controlMode == .walk, sceneActive, !movementLocked {
            _ = walk.start()
        }
    }

    func openCollection() {
        showCollection = true
        isPaused = true
        walk.stop()
    }

    func closeCollection() {
        showCollection = false
        isPaused = showSettings
        if controlMode == .walk, sceneActive, !movementLocked {
            _ = walk.start()
        }
    }

    func requestCycleInspect() {
        cycleInspectRequested = true
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            sceneActive = true
            music.handleSceneActive(true)
            if controlMode == .walk, !movementLocked {
                _ = walk.start()
            }
        default:
            sceneActive = false
            music.handleSceneActive(false)
            walk.stop()
        }
    }

    func collect(_ kind: CloverKind) {
        switch kind {
        case .three:
            threeLeafCount += 1
        case .four:
            fourLeafCount += 1
        }
        recentKinds.insert(kind, at: 0)
        if recentKinds.count > 12 {
            recentKinds.removeLast()
        }
        persist()

        let caption: String
        switch kind {
        case .four:
            caption = SpecimenMoment.fourCaptions[fourFindCount % SpecimenMoment.fourCaptions.count]
            fourFindCount += 1
            music.playFindChime()
        case .three:
            caption = SpecimenMoment.threeCaptions[threeFindCount % SpecimenMoment.threeCaptions.count]
            threeFindCount += 1
        }
        specimen = SpecimenMoment(kind: kind, caption: caption)
        specimenClearAt = Date().addingTimeInterval(SpecimenMoment.duration)
        focusedClover = nil
        pickAvailable = false
        walk.stop()
    }

    func noteStep() {
        feltStep = true
        stepClearAt = Date().addingTimeInterval(0.45)
    }

    func tickHUD() {
        if let specimenClearAt, Date() >= specimenClearAt {
            specimen = nil
            self.specimenClearAt = nil
            if controlMode == .walk, sceneActive, !movementLocked {
                _ = walk.start()
            }
        }
        if let stepClearAt, Date() >= stepClearAt {
            feltStep = false
            self.stepClearAt = nil
        }
    }

    var walkStatusText: String? {
        guard controlMode == .walk else { return nil }
        if !walkHardwareAvailable {
            return PrivacyCopy.simulatorPill
        }
        if feltStep {
            return PrivacyCopy.stepPill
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
        static let threeLeafCount = "threeLeafCount"
        static let fourLeafCount = "fourLeafCount"
        static let recentCloverKinds = "recentCloverKinds"
    }
}
