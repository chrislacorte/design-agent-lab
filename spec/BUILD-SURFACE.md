# Build-Oberfläche — iOS Hybrid-Architektur

Dieses Projekt nutzt eine **Hybrid-Architektur** für iOS-App-Entwicklung mit Cursor Cloud Agents.

## Gewählte Strategie: Cloud Agent + GitHub Actions + Local Mac

| Schicht | Plattform | Aufgabe |
|---------|-----------|---------|
| **Cloud Agent** | Linux (Cursor Cloud VM) | Ideation, PRD, Figma→SwiftUI, Design-Tokens, Codegen, PRs |
| **GitHub Actions** | `macos-latest` | `xcodebuild`, Simulator-Tests, `.ipa`-Artefakte (unsigned) |
| **Local Agent** | Dein Mac | Simulator, Signing, TestFlight, App Store Connect |

## Warum Hybrid?

- Cloud Agents laufen auf **Ubuntu** — kein Xcode, kein iOS SDK, kein Simulator.
- `xcodebuild` und Code Signing erfordern **macOS**.
- GitHub Actions `macos-latest` liefert reproduzierbare iOS-Builds ohne dedizierten Mac mini.
- Local Agent auf deinem Mac beschleunigt Feinjustierung, Screenshots und App-Store-Upload.

## Deployment Target

| Target | Wann wählen |
|--------|-------------|
| **iOS 16.0** | Breite Geräteabdeckung, Standard für neue Apps |
| **iOS 18.0** | Nur wenn du bewusst iOS-18-APIs nutzen willst |

Documentiere die Wahl in `spec/APP.md` → `IPHONEOS_DEPLOYMENT_TARGET`.

## CI-Gate

Jeder Push auf `cursor/**`-Branches und `main` triggert [`.github/workflows/ios-build.yml`](../.github/workflows/ios-build.yml).

Der Orchestrator-Agent wartet auf grünes CI (oder liest Build-Logs bei Fehlern) bevor er dich zum Review einlädt.

## Secrets (GitHub → Settings → Secrets)

Für Release-Pipeline optional konfigurieren:

| Secret | Zweck |
|--------|-------|
| `APPLE_CERTIFICATE_BASE64` | Apple Distribution Certificate |
| `APPLE_CERTIFICATE_PASSWORD` | P12-Passwort |
| `APPLE_PROVISIONING_PROFILE_BASE64` | App Store Provisioning Profile |
| `APPLE_ID` | Apple-ID für Upload |
| `APPLE_APP_SPECIFIC_PASSWORD` | App-spezifisches Passwort |
| `APPLE_TEAM_ID` | Team-ID aus Developer Portal |
| `APP_STORE_CONNECT_API_KEY_ID` | ASC API Key (empfohlen für CI) |
| `APP_STORE_CONNECT_ISSUER_ID` | ASC Issuer ID |
| `APP_STORE_CONNECT_API_KEY_BASE64` | ASC `.p8` Key (Base64) |

Ohne Secrets: CI baut und testet **unsigned** — ausreichend für Entwicklung und Pilot.

## Nächste Schritte für dich

1. GitHub Repo mit Actions aktivieren
2. Optional: Apple-Zertifikate als Secrets hinterlegen
3. Auf dem Mac: Repo klonen, `apps/<App>/<App>.xcodeproj` in Xcode öffnen
4. Cloud Environment anlegen → [SETUP.md](../SETUP.md)
