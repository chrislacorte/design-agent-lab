# Security — Richtlinien & Review-Checkliste

Jede App **muss** den Security-SubAgent passieren, bevor ein PR als review-bereit gilt oder Release vorbereitet wird.

**Grundsatz:** Local-first, kein Login — so weit wie möglich. Backend, Accounts und Cloud-Sync nur wenn der Nutzer es explizit verlangt.

Details pro App: [`spec/security-reviews/`](./security-reviews/) (Review-Bericht pro App)

---

## Architektur-Präferenz (Default)

| Priorität | Muster | Wann |
|-----------|--------|------|
| **1 (bevorzugt)** | Rein lokal, offline | Notizen, Timer, Tracker ohne Sync |
| **2** | Lokal + optional iCloud (Apple) | Sync ohne eigenes Backend |
| **3** | Backend mit Auth | Nur auf Nutzerwunsch; Security-Review Pflicht |

Product-SubAgent dokumentiert die Wahl im PRD (Abschnitt **Security & Datenspeicherung**).

---

## Secrets & API Keys

| Regel | Details |
|-------|---------|
| **Niemals im Git** | Keine API Keys, Tokens, Passwörter, `.p8`, `.pem`, `GoogleService-Info.plist` mit echten Keys |
| **Keine Hardcodes** | Kein `let apiKey = "sk-..."` im Swift-Code |
| **Konfiguration** | Secrets über Xcode Build Settings + `.xcconfig` (gitignored) oder GitHub Secrets (CI) |
| **Beispiel-Dateien** | Nur Platzhalter: `Secrets.xcconfig.example`, `.env.example` |
| **Rotation** | Wenn ein Key geleakt wurde: sofort rotieren, nie in Commit-History belassen |

### Erlaubte Muster

```swift
// ✅ Aus Build-Konfiguration (Wert nicht im Repo)
let apiKey = Bundle.main.object(forInfoDictionaryKey: "API_KEY") as? String

// ✅ Keychain für nutzerbezogene Tokens
KeychainService.save(token, for: "authToken")

// ❌ NIEMALS
let apiKey = "AIzaSyB..." // hardcoded
```

---

## Nutzerdaten & Datenschutz

| Regel | Details |
|-------|---------|
| **Minimierung** | Nur Daten erheben, die für die Funktion nötig sind |
| **Keine Logs mit PII** | Kein `print(noteText)`, kein Analytics mit Inhalten |
| **UserDefaults** | Nur für **nicht-sensitive** Einstellungen (Theme, Session-Zähler, letzte Dauer) |
| **Keychain** | Für Tokens, Passwörter, API-Keys auf dem Gerät |
| **SwiftData / Core Data** | Lokal ok; bei sensiblen Health-Daten: Data Protection (`NSFileProtectionComplete`) |
| **Kein Klartext-Export** | Nutzerdaten nicht unverschlüsselt in Shared Container oder App Group ohne Schutz |

### Speicher-Matrix

| Datentyp | Empfohlen | Vermeiden |
|----------|-----------|-----------|
| App-Einstellungen | UserDefaults | — |
| Notiz-Inhalte (lokal) | SwiftData / Datei mit File Protection | UserDefaults für lange Texte |
| Auth-Token | Keychain | UserDefaults, plist |
| Health / Finanzen | Keychain + verschlüsselte DB | Cloud ohne E2E |

---

## Netzwerk (falls nötig)

| Regel | Details |
|-------|---------|
| **HTTPS only** | App Transport Security — kein `NSAllowsArbitraryLoads` ohne Begründung |
| **Zertifikate** | System-Trust; Certificate Pinning nur wenn PRD es verlangt |
| **Keine Secrets in URLs** | API Keys im Header (`Authorization`), nie als Query-Parameter |
| **Timeout & Fehler** | Keine sensiblen Details in Fehlermeldungen an den Nutzer |

Wenn **kein Netzwerk** nötig: im PRD explizit „offline-only" — Security-Review vereinfacht.

---

## Login & Authentifizierung

**Default: kein Login.**

Falls Login erforderlich:

- Sign in with Apple bevorzugen (App-Store-Pflicht bei Drittanbieter-Login)
- Tokens nur in Keychain
- Keine Passwörter im Klartext speichern
- Session-Timeout dokumentieren
- Privacy Manifest + Datenschutzerklärung aktualisieren

---

## Code-Review-Punkte (Security-SubAgent)

Der SubAgent prüft und dokumentiert in `spec/security-reviews/{app}.md`:

### 1. Repository-Scan

- [ ] `grep`-Scan: keine Hardcoded-Secrets (`api_key`, `secret`, `password`, `Bearer `, `sk-`, `AIza`)
- [ ] `.gitignore` enthält: `*.xcconfig` (local secrets), `.env`, `Secrets/`, `GoogleService-Info.plist`
- [ ] Keine echten Credentials in `fastlane/`, CI-Logs, PR-Beschreibungen

### 2. App-Code

- [ ] Keine sensiblen Daten in `print()` / `NSLog()` / Crash Reports
- [ ] UserDefaults nur für unkritische Werte (oder begründet + dokumentiert)
- [ ] Keychain für alles Sensitive
- [ ] `PrivacyInfo.xcprivacy` vollständig und korrekt
- [ ] Info.plist: nur nötige Usage Descriptions

### 3. Architektur

- [ ] PRD-Abschnitt Security ausgefüllt
- [ ] Local-first bevorzugt oder Backend-Begründung vorhanden
- [ ] Kein unnötiger Netzwerk-/Login-Umfang

### 4. CI & Release

- [ ] GitHub Secrets für Signing — nicht im Repo
- [ ] Artefakte enthalten keine Nutzerdaten
- [ ] Test-Fixtures ohne echte PII

### 5. Ergebnis

- [ ] **bestanden** — PR darf zum Nutzer-Review
- [ ] **blockiert** — Findings liste + SwiftUI/Architect fixen, erneut prüfen

---

## Security-SubAgent im Workflow

```
Product → Design → Architect → SwiftUI → QA → Security → Release
                                              ↑
                                    Pflicht vor Nutzer-Review
```

Bei Iteration-Bot: Security erneut auslösen wenn geändert wurde:

- Netzwerk-Code, Auth, Speicher, neue Berechtigungen, neue Dependencies

---

## Verwandte Dateien

- Review-Berichte: [`spec/security-reviews/`](./security-reviews/)
- App Store Privacy: [`spec/APP-STORE.md`](./APP-STORE.md)
- Agent-Prompt: [`AGENT-PROMPTS.md`](../AGENT-PROMPTS.md) → Security-SubAgent
