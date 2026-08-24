# Clover Planet

A small iOS 17 game: you wander an endless Ghibli-like meadow, look closely at clover, and keep three-leaf or four-leaf plants in a local pouch. There is no account, no ads, no server, and nothing is tracked.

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
- **Device:** Settings → Walk. iOS will ask for Motion. Steps and device direction move the character. If you decline, Manual stays on and Settings explains why. There is no permission loop.
- Hold the **magnifier** (right) to inspect clover in front of you. Three-leaf and four-leaf can both be selected. The camera zooms onto the chosen plant; **Keep** adds it to your pouch and shows a close-up. **Next** cycles if several are in view. Chunk `(0,0)` has a three-leaf and a four-leaf near the start.
- Top-left pouch opens your collection (counts stay on this iPhone).
- Gear (top-right) is Settings: music on/off, volume, Manual/Walk, walk sensitivity.

Music is a procedural pad (no audio files). It is on by default. It stops when the app backgrounds, as does Motion hardware.

## Privacy

Nothing is tracked. App Privacy intent is **Data Not Collected**.

- No analytics, ads, IDFA, `identifierForVendor`, install UUID, iCloud sync, or `URLSession`.
- Motion samples exist only in RAM while Walk mode is on. They are never written to disk, never logged, never sent.
- Settings stores local flags in `UserDefaults`: `musicEnabled`, `musicVolume`, `controlMode`, `walkSensitivity`, `hasSeenIntro`, plus pouch counts `threeLeafCount`, `fourLeafCount`, and `recentCloverKinds`. Nothing leaves the device.
- `PrivacyInfo.xcprivacy` sets `NSPrivacyTracking` to false.

The one-line Settings copy: “Nothing is tracked. Motion is used only to walk, and only on this device.”

## Later (not built)

A physical four-leaf clover by mail is a story for a later version. v1 does not collect an address, does not talk to a server, and does not sell anything.

## Cloud Agent

This project was assembled by a Cloud Agent on Linux. **It could not run the iOS Simulator or Xcode.** Please build on a Mac to confirm lighting, audio, and joystick feel.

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
