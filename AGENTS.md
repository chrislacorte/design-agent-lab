# iOS App Agent Lab — Agent Instructions

Cloud- und Local Agents nutzen diese Datei als zentrale Anleitung für den **iOS App Superagenten**.

## Ziel

Aus einer Nutzer-Idee (+ Screenshots, Figma-Designs, Kontext) eine **App-Store-taugliche iOS-App** (iOS 16+, optional iOS 18-only Features) im Hintergrund bauen — mit minimalem manuellem Eingriff. Der Nutzer feinjustiert über `FEEDBACK.md`, PR-Kommentare oder Screenshots.

## Hybrid-Architektur

| Wo | Was |
|----|-----|
| **Cloud Agent (Linux)** | PRD, Design-Tokens, SwiftUI-Code, Figma→Code, PRs |
| **GitHub Actions (macOS)** | `xcodebuild`, Simulator-Tests, Artefakte |
| **Local Agent (Mac)** | Simulator, Signing, App Store Connect Upload |

Details: [`spec/BUILD-SURFACE.md`](spec/BUILD-SURFACE.md)

## Orchestrator-Regeln

1. Lies zu Beginn jedes Runs: `FEEDBACK.md`, `spec/APP.md`, `spec/ACCEPTANCE.md`, `spec/APP-STORE.md`, **`spec/SECURITY.md`**, relevante `prd/*.md`, `design/figma-links.md`, `spec/security-reviews/`
2. Halte Zustand in **Git-Dateien**, nicht nur im Chat
3. Starte SubAgents in dieser Reihenfolge: **Product → Design → Architect → SwiftUI → QA → Security** (Release optional)
4. **Iteration-Bot** übernimmt Follow-ups aus `FEEDBACK.md` ohne vollen Orchestrator-Lauf
5. Committe inkrementell auf `cursor/<app-name>-77af` Branches
6. Warte auf grünes CI (`ios-build.yml`) **und bestandenes Security-Review** bevor du den Nutzer zum Review einlädst
7. Bei Build-Fehlern: QA-SubAgent liest Logs, SwiftUI-SubAgent fixt, erneut CI
8. Bei Security-Findings: Security-SubAgent dokumentiert, SwiftUI/Architect fixen, erneut Security

## SubAgent-Rollen

| Rolle | Aufgabe | Output |
|-------|---------|--------|
| **Product** | Idee verfeinern, Scope klären | `prd/<app>.md`, `spec/ACCEPTANCE.md` |
| **Design** | Figma/Screenshots → Tokens | `tokens/*.swift`, `design/`, App `DesignTokens/` |
| **Architect** | App-Typ, Scaffold, Compliance-Basis | `spec/APP.md`, Xcode-Projekt in `apps/` |
| **SwiftUI Builder** | Views, ViewModels, Services | Swift-Code in `apps/<app>/` |
| **Iteration** | Feinjustierung aus Feedback | Updates in Code + `FEEDBACK.md` Status |
| **QA** | CI triggern, Logs lesen | Fixes oder grünes CI |
| **Security** | Secrets, Datenschutz, Local-first | `spec/security-reviews/{app}.md` |
| **Release** | App Store Vorbereitung | `metadata/`, `fastlane/` |

Copy-Paste-Prompts: [`AGENT-PROMPTS.md`](AGENT-PROMPTS.md)

## App-Typen (iOS)

| Typ | Kennzeichen |
|-----|-------------|
| Single-Screen | Eine `NavigationStack`-Root-View |
| Tab-App | `TabView` mit 2–5 Tabs |
| Navigation-App | `NavigationStack` + Detail-Flows |
| iOS 18+ App | Nutzt neue APIs (z. B. `Tab`/`TabView`-Erweiterungen) — nur wenn `IPHONEOS_DEPLOYMENT_TARGET = 18.0` |

Architect wählt Typ und dokumentiert in `spec/APP.md`.

## Security-first (Default)

**Bevorzugt:** Local-first Apps **ohne Login**, ohne Backend, ohne Netzwerk.

| Thema | Regel |
|-------|-------|
| API Keys | Niemals im Git oder Hardcoded — nur Keychain / Build Secrets |
| Nutzerdaten | Keine Leaks; keine PII in Logs; UserDefaults nur für Unkritisches |
| Persistenz | Keychain für Secrets; SwiftData + File Protection für sensible Inhalte |
| Login | Nur wenn Nutzer es verlangt — dann Sign in with Apple |
| Review | Jede App durchläuft **Security-SubAgent** vor Release |

Details: [`spec/SECURITY.md`](spec/SECURITY.md)

## Design-Input (Figma & Screenshots)

| Input | Vorgehen |
|-------|----------|
| **Figma-URL** | Skill **figma-swiftui** + Figma MCP `get_design_context` mit `clientLanguages: swift`, `clientFrameworks: swiftui` |
| **Screenshot** | Visuelle Referenz; Tokens in `tokens/` extrahieren |
| **Figma-File ohne URL** | Nutzer nach Link fragen oder Screenshot verwenden |

Design-Links in `design/figma-links.md` pflegen (Datei, Frame, letzte Sync-Zeit).

## App-Store-Konformität

Vor jedem PR prüfen (Details: [`spec/APP-STORE.md`](spec/APP-STORE.md)):

- `PrivacyInfo.xcprivacy` für genutzte APIs (UserDefaults, Kamera, etc.)
- Keine privaten / undocumented APIs
- `Info.plist`: Usage Descriptions für Berechtigungen
- Accessibility: VoiceOver-Labels, Dynamic Type
- Dark Mode + verschiedene iPhone-Größen
- Kein Placeholder-Content in Release-Builds

## Datei-Konventionen

```
spec/APP.md              — App-Typ, Architektur, Deployment Target
spec/ACCEPTANCE.md       — Definition of Done
spec/APP-STORE.md        — App-Store-Checkliste
spec/SECURITY.md         — Security-Richtlinien & Review-Checkliste
spec/security-reviews/   — Security-Review-Bericht pro App
spec/BUILD-SURFACE.md    — Hybrid Build-Strategie
prd/<name>.md            — Produktanforderungen
design/figma-links.md    — Figma-Referenzen
tokens/                  — Design-Tokens (Swift, iOS)
apps/<name>/             — Xcode-Projekt pro App
FEEDBACK.md              — Nutzer-Feinjustierung (Iteration-Bot)
metadata/<app>/          — App Store Metadaten
```

## CI

- Workflow: `.github/workflows/ios-build.yml`
- Trigger: push `main`, `cursor/**`, `workflow_dispatch`
- Pilot-Scheme: `QuickNoteIOS`

## Skills

- **figma-swiftui** — Figma ↔ SwiftUI Translation
- **figma-design-to-code** — vor `get_design_context`
- **implement-from-prd** — PRD-basierte Planung
- **check-prd-alignment** — Abgleich Code vs. PRD vor PR
- **Snyk MCP** (optional) — Dependency-/Secret-Scan bei neuen Packages

## Was Agents NICHT tun

- App Store Review beantworten (menschlich)
- Zertifikate ohne konfigurierte Secrets signieren
- Auf Linux kompilieren oder iOS-Simulator starten
- iOS 18-only APIs nutzen wenn Deployment Target 16.x ist

## Testing

- Unit-Tests in `apps/<app>/<App>Tests/`
- CI führt `xcodebuild test` auf iOS Simulator aus
- GUI-Tests: Local Agent + Simulator auf dem Mac
- Design-Abgleich: Screenshots aus Simulator vs. Figma/Screenshot-Input
