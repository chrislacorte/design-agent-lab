# Akzeptanzkriterien — QuickNote (Pilot)

Definition of Done für den ersten End-to-End-Agent-Loop.

## Funktional

- [x] App erscheint als Icon in der Menu Bar
- [x] Klick auf Icon öffnet Popover mit Textfeld
- [x] Eingegebener Text wird in UserDefaults persistiert
- [x] Nach App-Neustart ist der letzte Text wieder vorhanden
- [x] „Löschen"-Button leert Text und Speicher
- [x] Zeichenzähler zeigt aktuelle Länge

## UI / Design

- [x] Nutzt Design-Tokens aus `tokens/` (Farben, Typografie)
- [x] Dark Mode unterstützt (system adaptive)
- [x] Mindestbreite Popover: 280pt
- [x] SF Symbol `note.text` als Menu-Bar-Icon

## Technisch

- [x] Kompiliert auf `macos-latest` via GitHub Actions
- [x] Unit-Tests für `NoteStore` grün
- [x] `LSUIElement = true` (kein Dock-Icon)
- [x] App Sandbox aktiviert
- [x] Privacy Manifest vorhanden

## Agent-Loop

- [x] `spec/APP.md` beschreibt App-Typ und Architektur
- [x] `prd/quicknote.md` enthält Produktanforderungen
- [x] `FEEDBACK.md` als Kanal für Feinjustierung
- [x] `AGENT-PROMPTS.md` mit Orchestrator + SubAgent-Rollen

## Release (Phase 3 — optional)

- [ ] Code Signing in CI (Secrets konfiguriert)
- [ ] Notarisierung
- [ ] App Store Metadata ausgefüllt
- [ ] Screenshots für App Store Connect
