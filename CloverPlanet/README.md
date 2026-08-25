# Clover Planet

A small iOS 17 game: you wander an endless Ghibli-like meadow-planet, hold a lens over three-leaf or four-leaf clover, and keep plants in a rucksack. There is no account, no ads, no server, and nothing is tracked.

This is **v1**. It is a quiet walk with a joystick (and optional Walk mode on a real iPhone). It is not multiplayer, not AR, and it does not mail anyone a real clover.

## Open in Xcode

You need a Mac with **Xcode 15+** (iOS 17 SDK).

1. If you already have `CloverPlanet.xcodeproj` (it ships in this folder), open it:

   ```bash
   open CloverPlanet/CloverPlanet.xcodeproj
   ```

2. Or regenerate the project with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

   ```bash
   cd CloverPlanet
   xcodegen generate
   open CloverPlanet.xcodeproj
   ```

3. Select the **Clover Planet** scheme, pick an **iPhone simulator**, and press Run.
4. Signing: choose **your** Team under the CloverPlanet target. This repo does not include a Team ID.

## Play

- **Simulator:** the joystick is the demo. Walk mode compiles but has no pedometer — you will see `Simulator: use joystick`.
- Hold the **magnifier** (right). A round lens shows the chosen clover large (three leaflets or four). The camera also drops toward the grass. **Keep** puts it in the rucksack. **Next** cycles if several are in view. Chunk `(0,0)` has a three-leaf and a four-leaf near the start.
- Top-left **rucksack** opens twelve pockets of what you kept (on this iPhone only).
- Walk forever: new meadow chunks stream in; old ones leave. There is no edge of the world.
- Gear (top-right) is Settings: music, Manual/Walk, walk sensitivity.

Music is a procedural pad (no audio files). It is on by default. It stops when the app backgrounds, as does Motion hardware.

## Walk mode on a real iPhone

This Cloud Agent cannot run Core Motion. Please test on a device:

1. Settings → **Walk**. Allow Motion when iOS asks (once; no nag loop).
2. Hold the phone in front of you. Walk about ten steps — the character should move, and a calm **Schritt** pill should flash. No numbers are shown.
3. Turn in place; heading should follow the phone (the back of the phone is forward).
4. Background the app: music and motion hardware stop. Return: they resume if Walk is still on.
5. Decline Motion: Manual stays, Settings explains, joystick still works.

If steps feel too fast or slow, use Walk sensitivity (0.5×–2×).

## Privacy

Nothing is tracked. App Privacy intent is **Data Not Collected**.

- No analytics, ads, IDFA, `identifierForVendor`, install UUID, iCloud sync, or `URLSession`.
- Motion samples exist only in RAM while Walk mode is on. They are never written to disk, never logged, never sent. No GPS.
- Settings stores local flags in `UserDefaults`: `musicEnabled`, `musicVolume`, `controlMode`, `walkSensitivity`, `hasSeenIntro`, plus rucksack counts `threeLeafCount`, `fourLeafCount`, and `recentCloverKinds`. Nothing leaves the device.
- `PrivacyInfo.xcprivacy` sets `NSPrivacyTracking` to false.

The one-line Settings copy: “Nothing is tracked. Motion is used only to walk, and only on this device.”

## Later (not built)

A physical four-leaf clover by mail is a story for a later version. v1 does not collect an address, does not talk to a server, and does not sell anything.

## Cloud Agent

This project was assembled by a Cloud Agent on Linux. **It could not run the iOS Simulator or Xcode.** Please build on a Mac to confirm lighting, the lens, audio, and joystick feel. Walk mode needs a physical iPhone.

## Layout

```
CloverPlanet/
  project.yml
  CloverPlanet.xcodeproj
  CloverPlanet/
    App/
    Game/
    Input/
    World/
    Audio/
    Privacy/
    Resources/Assets.xcassets
    Info.plist
    PrivacyInfo.xcprivacy
```
