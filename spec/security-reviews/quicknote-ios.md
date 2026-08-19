# Security Review — QuickNoteIOS

**Datum:** 2026-08-19  
**Reviewer:** Security-SubAgent  
**Status:** bestanden  
**App-Pfad:** `apps/QuickNoteIOS/`

## Architektur-Zusammenfassung

| Eigenschaft | Wert |
|-------------|------|
| Local-first | ja |
| Login erforderlich | nein |
| Netzwerk | nein |
| Persistenz | UserDefaults (Notiz-Text lokal) |

## PRD Security-Abschnitt

- [x] `prd/quicknote-ios.md` — offline-only

## Repository-Scan

- [x] Keine Hardcoded API Keys / Secrets
- [x] Keine Secrets in Config-Dateien

## App-Code

- [x] Keine PII in Logs
- [x] UserDefaults für Notiz-Text — akzeptabel für lokale MVP-Notiz ohne Sync; für Production mit sensiblen Inhalten: Migration zu SwiftData + File Protection empfohlen
- [x] `PrivacyInfo.xcprivacy` vorhanden
- [x] Info.plist minimal

## Netzwerk

- [x] Nicht zutreffend

## Findings

| # | Schwere | Datei | Beschreibung | Status |
|---|---------|-------|--------------|--------|
| 1 | info | SessionStore.swift | Langfristig: Notiz-Inhalte in SwiftData mit File Protection statt UserDefaults | offen (optional) |

## Ergebnis

- [x] **bestanden** — MVP ok; Finding #1 ist Empfehlung, kein Blocker
