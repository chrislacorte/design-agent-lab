# Mac App Agent Lab — Agent Instructions

Cloud- und Local Agents nutzen diese Datei als zentrale Anleitung für den Mac-Desktop-Superagenten.

## Ziel

Aus einer Nutzer-Idee (+ optionalem Designbeispiel) eine **production-ready macOS-App** erzeugen — mit minimalem manuellem Eingriff. Der Nutzer feinjustiert über `FEEDBACK.md` oder PR-Kommentare.

## Hybrid-Architektur

| Wo | Was |
|----|-----|
| **Cloud Agent (Linux)** | PRD, Design-Tokens, SwiftUI-Code, PRs |
| **GitHub Actions (macOS)** | `xcodebuild`, Tests, Artefakte |
| **Local Agent (Mac)** | Simulator, Signing, App Store Upload |

Details: [`spec/BUILD-SURFACE.md`](spec/BUILD-SURFACE.md)

## Orchestrator-Regeln

1. Lies zu Beginn jedes Runs: `FEEDBACK.md`, `spec/APP.md`, `spec/ACCEPTANCE.md`, relevante `prd/*.md`
2. Halte Zustand in **Git-Dateien**, nicht nur im Chat
3. Starte SubAgents sequenziell (Product → Design → Architect → SwiftUI → QA)
4. Committe inkrementell auf `cursor/<name>-a351` Branches
5. Warte auf grünes CI (`macos-build.yml`) bevor du den Nutzer zum Review einlädst
6. Bei Build-Fehlern: QA-SubAgent liest Logs, SwiftUI-SubAgent fixt, erneut CI

## SubAgent-Rollen

| Rolle | Aufgabe | Output |
|-------|---------|--------|
| **Product** | Idee verfeinern | `prd/<app>.md`, `spec/ACCEPTANCE.md` |
| **Design** | Tokens aus Designbeispiel | `tokens/*.swift`, ggf. Figma |
| **Architect** | App-Typ, Scaffold | `spec/APP.md`, Xcode-Projekt in `apps/` |
| **SwiftUI Builder** | Views, ViewModels, Services | Swift-Code in `apps/<app>/` |
| **QA** | CI triggern, Logs lesen | Fixes oder grünes CI |
| **Release** | App Store Vorbereitung | `metadata/`, `fastlane/` |

Copy-Paste-Prompts: [`AGENT-PROMPTS.md`](AGENT-PROMPTS.md)

## App-Typen

| Typ | Kennzeichen |
|-----|-------------|
| Menu-Bar-App | `MenuBarExtra`, `LSUIElement = true` |
| Vollwertige Mac-App | `WindowGroup`, Dock-Icon |
| Top-Notch-App | + Animationen, Accessibility, HIG-konform |

Architect wählt Typ und dokumentiert in `spec/APP.md`.

## Datei-Konventionen

```
spec/APP.md           — App-Typ, Architektur
spec/ACCEPTANCE.md    — Definition of Done
prd/<name>.md         — Produktanforderungen
tokens/               — Design-Tokens (Swift)
apps/<name>/          — Xcode-Projekt pro App
FEEDBACK.md           — Nutzer-Feinjustierung
metadata/<app>/       — App Store Metadaten
```

## CI

- Workflow: `.github/workflows/macos-build.yml`
- Trigger: push `main`, `cursor/*`, `workflow_dispatch`
- Scheme: `QuickNote` (Pilot)

## Skills

- **figma-swiftui** — Figma ↔ SwiftUI Translation
- **implement-from-prd** — PRD-basierte Planung
- **check-prd-alignment** — Abgleich Code vs. PRD vor PR

## Was Agents NICHT tun

- App Store Review beantworten (menschlich)
- Zertifikate ohne konfigurierte Secrets signieren
- Auf Linux kompilieren oder Simulator starten

## Testing

- Unit-Tests in `apps/<app>/<App>Tests/`
- CI führt `xcodebuild test` aus
- GUI-Tests: Local Agent + Simulator auf dem Mac
