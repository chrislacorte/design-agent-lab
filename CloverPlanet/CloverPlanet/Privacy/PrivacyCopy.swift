import Foundation

enum PrivacyCopy {
    static let settingsLine = "Nothing is tracked. Motion is used only to walk, and only on this device."

    static let motionDenied = "Walk mode needs Motion permission. The joystick still works. You can turn Motion on later in iOS Settings if you want to walk."

    static let motionUnavailable = "This device (or Simulator) cannot read steps. Use the joystick — it is the same meadow."

    static let introTitle = "Clover Planet"

    static let introBody = "A small wanderer. An endless meadow-planet. Hold the lens over three-leaf or four-leaf clover and keep it in the rucksack."

    static let introBegin = "Begin"

    static let walkingPill = "Walking"

    static let stepPill = "Schritt"

    static let simulatorPill = "Simulator: use joystick"

    static let collectionLine = "Kept clovers stay on this iPhone. Nothing is sent anywhere."

    static let sackEmpty = "The rucksack is empty. Hold the lens, choose a clover, and keep it."
}
