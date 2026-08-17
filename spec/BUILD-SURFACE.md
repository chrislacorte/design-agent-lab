# Build-Oberfläche — Entscheidung

Dieses Projekt nutzt eine **Hybrid-Architektur** für macOS-App-Entwicklung mit Cursor Agents.

## Gewählte Strategie: Local Mac + GitHub Actions (empfohlen)

| Schicht | Plattform | Aufgabe |
|---------|-----------|---------|
| **Cloud Agent** | Linux (Cursor Cloud VM) | Ideation, PRD, Design-Tokens, SwiftUI-Codegen, PRs |
| **GitHub Actions** | `macos-latest` | `xcodebuild`, Unit-Tests, Artefakt-Upload, CI-Gate |
| **Local Agent** | Dein Mac | Schnelle Iteration, Simulator, Signing, Notarisierung |

## Warum Hybrid?

- Cloud Agents laufen auf **Ubuntu** — kein Xcode, kein macOS SDK.
- `xcodebuild`, Simulator und Code Signing erfordern **macOS**.
- GitHub Actions `macos-latest` liefert reproduzierbare Builds ohne dedizierten Mac mini.
- Local Agent auf deinem Mac beschleunigt Feinjustierung und App-Store-Upload.

## Alternativen

| Option | Wann sinnvoll |
|--------|---------------|
| **Nur GitHub Actions** | Kein Mac lokal, aber Apple Developer Account + Secrets in GitHub |
| **Self-hosted Mac mini** | Viele Builds/Tag, schnellere CI, volle Kontrolle über Signing |
| **Nur Local Agent** | Solo-Entwicklung, kein CI — nicht empfohlen für Agent-Loops |

## CI-Gate

Jeder Push auf `cursor/*`-Branches und `main` triggert [`.github/workflows/macos-build.yml`](../.github/workflows/macos-build.yml).

Der Orchestrator-Agent wartet auf grünes CI (oder liest Build-Logs bei Fehlern) bevor er dich zum Review einlädt.

## Secrets (GitHub → Settings → Secrets)

Für Release-Pipeline (Phase 3) optional konfigurieren:

| Secret | Zweck |
|--------|-------|
| `APPLE_CERTIFICATE_BASE64` | Developer ID / Distribution Certificate |
| `APPLE_CERTIFICATE_PASSWORD` | P12-Passwort |
| `APPLE_PROVISIONING_PROFILE_BASE64` | Provisioning Profile |
| `APPLE_ID` | Apple-ID für Notarisierung |
| `APPLE_APP_SPECIFIC_PASSWORD` | App-spezifisches Passwort |
| `APPLE_TEAM_ID` | Team-ID aus Developer Portal |

Ohne Secrets: CI baut und testet **unsigned** — ausreichend für Entwicklung und Pilot.

## Nächste Schritte für dich

1. GitHub Repo mit Actions aktivieren
2. Optional: Apple-Zertifikate als Secrets hinterlegen
3. Auf dem Mac: Repo klonen, Local Agent für Simulator-Tests nutzen
