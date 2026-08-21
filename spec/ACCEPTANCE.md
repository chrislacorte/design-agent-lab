# Akzeptanzkriterien — TrailCanvas (MVP)

## Funktional

- [x] Nutzer kann Spur-Session starten und beenden
- [x] Schritte und Distanz werden während Session angezeigt
- [x] GPS-Punkte nur in aktiver Session (kein Background-Tracking)
- [x] Nach Session: 3D-Vorschau via CesiumJS
- [x] Nutzer kann Kunstwerk explizit speichern oder verwerfen
- [x] Galerie zeigt gespeicherte Spuren
- [x] Kunstwerk löschen möglich
- [x] Demo-Spur für Simulator ohne GPS

## Datenschutz

- [x] `NSLocationWhenInUseUsageDescription` gesetzt
- [x] Kein `UIBackgroundModes: location`
- [x] Persistenz nur für explizit gespeicherte Kunstwerke
- [x] `PrivacyInfo.xcprivacy` für UserDefaults

## UI / Design

- [x] Dark-Mode-first Aurora-Ästhetik
- [x] Tab-Navigation (Spur / Galerie)
- [x] VoiceOver-Labels auf Hauptaktionen
- [x] Dynamic Type über system fonts

## Technisch

- [ ] Kompiliert via GitHub Actions (`TrailCanvas` Scheme)
- [x] Unit-Tests für `WalkStore`
- [x] CesiumJS in gebündeltem HTML + WKWebView Bridge
- [x] Web-Prototyp unter `showcase/components/2026-08-21-trailcanvas/`

## Release (Phase 2 — manuell auf Mac)

- [ ] Apple Developer Team ID in Xcode
- [ ] App Icon 1024×1024
- [ ] TestFlight via fastlane
- [ ] App Store Review Einreichung
