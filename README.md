# iOS App Agent Lab

Ein **iOS App Superagent**-Setup für Cursor Cloud Agents: Du gibst eine App-Idee (+ Figma, Screenshots, Kontext), spezialisierte SubAgents verfeinern, designen und bauen im Hintergrund — du feinjustierst nur über `FEEDBACK.md` und den **Iteration-Bot**.

## Hybrid-Architektur

| Schicht | Plattform | Aufgabe |
|---------|-----------|---------|
| Cloud Agent | Linux (Cursor VM) | PRD, Figma→SwiftUI, Design-Tokens, Code |
| GitHub Actions | `macos-latest` | iOS Build, Simulator-Tests, Artefakte |
| Local Agent | Dein Mac | Simulator, Signing, TestFlight, App Store |

Details: [`spec/BUILD-SURFACE.md`](spec/BUILD-SURFACE.md)

## SubAgents

| Agent | Aufgabe |
|-------|---------|
| **Orchestrator** | Koordiniert den gesamten Flow |
| **Product** | Idee → PRD + Akzeptanzkriterien |
| **Design** | Figma/Screenshots → Design-Tokens |
| **Architect** | Xcode-Scaffold, App-Store-Basis |
| **SwiftUI Builder** | Views, ViewModels, Services |
| **Iteration-Bot** | Feinjustierung aus `FEEDBACK.md` |
| **QA** | CI grün halten |
| **Security** | Secrets, Datenschutz, Local-first Review |
| **Release** | App Store Metadaten |

Anleitung: [`AGENTS.md`](AGENTS.md) · Prompts: [`AGENT-PROMPTS.md`](AGENT-PROMPTS.md)

## Schnellstart

| Schritt | Dokument |
|---------|----------|
| Agent-Anweisungen | [AGENTS.md](./AGENTS.md) |
| Copy-Paste-Prompts | [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) |
| Cloud Environment Setup | [SETUP.md](./SETUP.md) |
| Feinjustierung | [FEEDBACK.md](./FEEDBACK.md) |
| Webhook-Automation | [AUTOMATION.md](./AUTOMATION.md) |
| App Store Checkliste | [spec/APP-STORE.md](./spec/APP-STORE.md) |
| Security-Richtlinien | [spec/SECURITY.md](./spec/SECURITY.md) |

## Projektstruktur

```
ios-app-agent-lab/
├── AGENTS.md                 # Orchestrator + SubAgent-Regeln
├── AGENT-PROMPTS.md          # Copy-Paste für Runs
├── FEEDBACK.md               # Deine Feinjustierung (Iteration-Bot)
├── design/
│   └── figma-links.md        # Figma-Referenzen
├── spec/
│   ├── APP.md                # App-Typ, Architektur
│   ├── ACCEPTANCE.md         # Definition of Done
│   ├── APP-STORE.md          # App-Store-Konformität
│   └── BUILD-SURFACE.md      # Hybrid Build-Strategie
├── prd/
│   └── quicknote-ios.md      # Pilot-PRD
├── tokens/
│   ├── Colors.swift
│   └── Typography.swift
├── apps/
│   └── QuickNoteIOS/         # Pilot iOS-App
├── metadata/                 # App Store Metadaten
├── fastlane/                 # Signierung + Upload
└── .github/workflows/
    └── ios-build.yml
```

## Pilot-App: QuickNoteIOS

Minimalistische Notiz-App für iOS 16+. Öffne `apps/QuickNoteIOS/QuickNoteIOS.xcodeproj` in Xcode auf deinem Mac.

## Beispiel-App: StillMind (Meditation)

Einfache Meditations-App mit Timer (3/5/10/15 Min.), Fortschrittsring, Pause und Session-Statistik.

```bash
cd apps/StillMind
xcodebuild -scheme StillMind \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build test
```

Öffne `apps/StillMind/StillMind.xcodeproj` in Xcode.

## Ersten Cloud-Agent-Run starten

1. Repo ist mit GitHub verbunden → [SETUP.md](./SETUP.md)
2. Cloud Environment anlegen (Agent-led setup)
3. Prompt aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) kopieren — z. B. **Orchestrator — Neue App-Idee**
4. Figma-Link und/oder Screenshots anhängen
5. Agent baut im Hintergrund; du reviewst PR + CI

## Design Agent Lab (Web-Showcase)

Das ursprüngliche Web-Showcase-Setup für HTML/CSS-Komponenten bleibt unter `showcase/` und `STYLE.md` verfügbar — unabhängig vom iOS-Workflow.

## CI

Jeder Push auf `main` oder `cursor/**` triggert den iOS-Build auf GitHub Actions (`macos-latest` + iOS Simulator).
