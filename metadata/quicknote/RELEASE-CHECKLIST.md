# Release Checklist — QuickNote

Vor App-Store-Einreichung abarbeiten.

## Code & Build

- [ ] Alle Punkte in `spec/ACCEPTANCE.md` erfüllt
- [ ] CI grün auf `macos-latest`
- [ ] Version in `Info.plist` erhöht (CFBundleShortVersionString, CFBundleVersion)
- [ ] Privacy Manifest (`PrivacyInfo.xcprivacy`) inhaltlich korrekt

## Signing (GitHub Secrets oder lokal)

- [ ] `APPLE_CERTIFICATE_BASE64` in GitHub Secrets
- [ ] `APPLE_PROVISIONING_PROFILE_BASE64` in GitHub Secrets
- [ ] `APPLE_TEAM_ID` gesetzt
- [ ] `fastlane release` erfolgreich (oder manuelles Archive in Xcode)

## App Store Connect

- [ ] App in App Store Connect angelegt
- [ ] Bundle ID: `com.macappagentlab.QuickNote`
- [ ] Metadaten aus `metadata/quicknote/de-DE/` eingetragen
- [ ] Screenshots (min. 1280×800) hochgeladen
- [ ] Privacy Nutrition Labels ausgefüllt (keine Datenerhebung)
- [ ] Export Compliance: keine Verschlüsselung über Standard-HTTPS hinaus

## Review

- [ ] Test-Anleitung für Apple Reviewer (falls nötig)
- [ ] Demo-Account: nicht erforderlich (kein Login)
- [ ] Einreichung durch Mensch — **nicht** automatisch

## Nach Release

- [ ] `FEEDBACK.md` für nächste Iteration vorbereiten
- [ ] `spec/ACCEPTANCE.md` für v1.1 erweitern
