# Security Review — {APP_NAME}

**Datum:** YYYY-MM-DD  
**Reviewer:** Security-SubAgent  
**Status:** offen | bestanden | blockiert  
**App-Pfad:** `apps/{APP_NAME}/`

## Architektur-Zusammenfassung

| Eigenschaft | Wert |
|-------------|------|
| Local-first | ja / nein |
| Login erforderlich | ja / nein |
| Netzwerk | ja / nein |
| Persistenz | UserDefaults / Keychain / SwiftData / Backend |

## PRD Security-Abschnitt

- [ ] `prd/{app}.md` enthält Abschnitt „Security & Datenspeicherung"

## Repository-Scan

- [ ] Keine Hardcoded API Keys / Secrets im Code
- [ ] Keine Secrets in committed Config-Dateien
- [ ] `.gitignore` schützt lokale Secret-Dateien

## App-Code

- [ ] Keine PII in Logs
- [ ] Sensitive Daten nicht in UserDefaults
- [ ] Keychain für Tokens (falls Auth)
- [ ] `PrivacyInfo.xcprivacy` korrekt
- [ ] Info.plist: minimale Berechtigungen

## Netzwerk (falls zutreffend)

- [ ] Nur HTTPS
- [ ] Kein `NSAllowsArbitraryLoads` ohne Begründung
- [ ] API Keys nicht in URL-Parametern

## Findings

| # | Schwere | Datei | Beschreibung | Status |
|---|---------|-------|--------------|--------|
| — | — | — | Keine Findings | — |

## Ergebnis

- [ ] **bestanden** — bereit für Nutzer-Review / Release
- [ ] **blockiert** — Fixes erforderlich (siehe Findings)

**Nächste Schritte:**

<!-- Security-SubAgent trägt hier Fix-Anweisungen ein -->
