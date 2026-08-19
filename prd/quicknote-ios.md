# PRD — QuickNoteIOS (Pilot)

## Problem

Nutzer brauchen eine schnelle Möglichkeit, kurze Notizen auf dem iPhone zu erfassen — ohne Account, ohne Komplexität.

## Lösung

Minimalistische iOS-App mit einem Textfeld. Text wird lokal gespeichert und beim nächsten Start wiederhergestellt.

## Zielgruppe

- iPhone-Nutzer ab iOS 16
- Menschen, die „schnell was notieren" wollen

## Kernfeatures (MVP)

1. **Texteditor** — Vollbild-Textfeld mit nativer Tastatur
2. **Auto-Save** — Speichern bei jeder Änderung (UserDefaults)
3. **Löschen** — Button leert Notiz und Speicher
4. **Zeichenzähler** — Sichtbar in der Navigation Bar

## User Stories

| Als … | möchte ich … | damit … |
|-------|--------------|---------|
| Nutzer | sofort tippen können | ich keine Zeit verliere |
| Nutzer | meinen Text nach App-Neustart sehen | nichts verloren geht |
| Nutzer | alles löschen können | ich neu starten kann |

## Privacy

- **Keine** Netzwerk-Anfragen
- **Keine** Analytics
- **Keine** Account-Daten
- Speicherung: UserDefaults (lokal auf Gerät)
- Privacy Manifest: `NSPrivacyAccessedAPICategoryUserDefaults` / `CA92.1`

## Security & Datenspeicherung

| Eigenschaft | Wert |
|-------------|------|
| Local-first | ja |
| Login | nein |
| Netzwerk | nein |
| Speicher | UserDefaults (Notiz-Text lokal) |
| API Keys | keine |

Security-Review: [`spec/security-reviews/quicknote-ios.md`](../spec/security-reviews/quicknote-ios.md)

## Out of Scope (v1)

- Mehrere Notizen / Ordner
- iCloud Sync
- Widgets
- Markdown / Rich Text
- Teilen / Export

## Erfolgskriterien

- CI grün (Build + Tests)
- App Store Checkliste in `spec/APP-STORE.md` erfüllt
- Nutzer kann in unter 2 Sekunden tippen (kein Login, kein Onboarding)
