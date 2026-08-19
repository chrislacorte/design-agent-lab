# Akzeptanzkriterien — QuickNoteIOS (Pilot)

Definition of Done für den ersten End-to-End-Agent-Loop.

## Funktional

- [x] App startet mit leerem oder gespeichertem Textfeld
- [x] Eingegebener Text wird in UserDefaults persistiert
- [x] Nach App-Neustart ist der letzte Text wieder vorhanden
- [x] „Löschen"-Button leert Text und Speicher
- [x] Zeichenzähler zeigt aktuelle Länge

## UI / Design

- [x] Nutzt Design-Tokens aus `tokens/` (Farben, Typografie)
- [x] Dark Mode unterstützt (system adaptive)
- [x] Safe Area respektiert
- [x] Navigation Bar mit Titel „QuickNote"

## Technisch

- [ ] Kompiliert auf `macos-latest` via GitHub Actions (iOS Simulator)
- [x] Unit-Tests für `NoteStore` vorhanden
- [x] `PrivacyInfo.xcprivacy` für UserDefaults
- [x] Deployment Target iOS 16.0

## Agent-Loop

- [x] `spec/APP.md` beschreibt App-Typ und Architektur
- [x] `prd/quicknote-ios.md` enthält Produktanforderungen
- [x] `FEEDBACK.md` als Kanal für Feinjustierung
- [x] `AGENT-PROMPTS.md` mit Orchestrator + SubAgent-Rollen
- [x] `AGENTS.md` mit Iteration-Bot-Regeln

## Release (Phase 3 — optional)

- [ ] Code Signing in CI (Secrets konfiguriert)
- [ ] App Store Metadata ausgefüllt
- [ ] Screenshots für App Store Connect (6.7", 6.5", iPad)
- [ ] TestFlight-Build hochgeladen
