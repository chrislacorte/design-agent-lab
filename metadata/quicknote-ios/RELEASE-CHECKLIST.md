# Release-Checkliste — QuickNoteIOS

## Vor TestFlight

- [ ] CI grün (`ios-build.yml`)
- [ ] Privacy Manifest aktuell
- [ ] App Icon 1024×1024 in Assets
- [ ] Bundle ID in Apple Developer Portal registriert
- [ ] Provisioning Profile (App Store Distribution)
- [ ] Screenshots: 6.7" iPhone, 6.5" iPhone, iPad Pro 12.9"

## App Store Connect

- [ ] Name, Untertitel, Beschreibung (de-DE) aus `metadata/quicknote-ios/de-DE/`
- [ ] Keywords
- [ ] Kategorie: Produktivität
- [ ] Altersfreigabe: 4+
- [ ] Datenschutz-Fragebogen: Keine Datenerhebung

## Einreichung

- [ ] Archive via Xcode oder fastlane
- [ ] Upload zu TestFlight
- [ ] Internes Testing
- [ ] **Manuell:** Review einreichen
