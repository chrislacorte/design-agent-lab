# Mac App Agent Lab

Ein **Mac-Desktop-Superagent**-Setup für Cursor Cloud Agents: Du gibst eine App-Idee (+ optional Designbeispiel), spezialisierte SubAgents verfeinern, designen und bauen — du feinjustierst nur über `FEEDBACK.md`.

## Hybrid-Architektur

| Schicht | Plattform | Aufgabe |
|---------|-----------|---------|
| Cloud Agent | Linux (Cursor VM) | PRD, Design-Tokens, SwiftUI-Code |
| GitHub Actions | `macos-latest` | Build, Tests, Artefakte |
| Local Agent | Dein Mac | Simulator, Signing, App Store |

Details: [`spec/BUILD-SURFACE.md`](spec/BUILD-SURFACE.md)

## Was der Agent macht

1. Liest `FEEDBACK.md`, `spec/`, `prd/`, `tokens/`
2. Product → Design → Architect → SwiftUI → QA (SubAgents)
3. Committet auf `cursor/*` Branches
4. CI baut auf macOS (`macos-build.yml`)
5. Du reviewst Ergebnis und trägst Feedback ein

## Schnellstart

| Schritt | Dokument |
|---------|----------|
| Agent-Anweisungen | [AGENTS.md](./AGENTS.md) |
| Copy-Paste-Prompts | [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) |
| Cloud Environment Setup | [SETUP.md](./SETUP.md) |
| Webhook-Automation | [AUTOMATION.md](./AUTOMATION.md) |
| Release / App Store | [metadata/quicknote/RELEASE-CHECKLIST.md](./metadata/quicknote/RELEASE-CHECKLIST.md) |

## Projektstruktur

```
mac-app-agent-lab/
├── AGENTS.md                 # Orchestrator + SubAgent-Regeln
├── AGENT-PROMPTS.md          # Copy-Paste für Runs
├── FEEDBACK.md               # Deine Feinjustierung
├── spec/
│   ├── APP.md                # App-Typ, Architektur
│   ├── ACCEPTANCE.md         # Definition of Done
│   └── BUILD-SURFACE.md      # Hybrid Build-Strategie
├── prd/
│   └── quicknote.md          # Pilot-PRD
├── tokens/
│   ├── Colors.swift
│   └── Typography.swift
├── apps/
│   └── QuickNote/            # Pilot Menu-Bar-App
├── metadata/                 # App Store Metadaten
├── fastlane/                 # Signierung + Notarisierung
└── .github/workflows/
    └── macos-build.yml
```

## Pilot-App: QuickNote

Menu-Bar-App für schnelle Notizen. Öffne `apps/QuickNote/QuickNote.xcodeproj` in Xcode auf deinem Mac.

```bash
# Lokal bauen (auf Mac)
cd apps/QuickNote
xcodebuild -scheme QuickNote -destination 'platform=macOS' build test
```

## CI

Jeder Push auf `main` oder `cursor/**` triggert den macOS-Build auf GitHub Actions.

## Nächste Schritte

1. Repo pushen → GitHub Actions aktivieren
2. Cloud Environment anlegen → [SETUP.md](./SETUP.md)
3. Ersten Agent-Run mit [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) starten
4. Optional: Webhook-Automation → [AUTOMATION.md](./AUTOMATION.md)
