# Release Pipeline — Signierung & App Store

Phase 3 der Mac App Agent Lab Roadmap.

## Voraussetzungen

1. **Apple Developer Program** ($99/Jahr) aktiv
2. App in [App Store Connect](https://appstoreconnect.apple.com) angelegt
3. GitHub Secrets konfiguriert (siehe `spec/BUILD-SURFACE.md`)

## GitHub Secrets für Release

| Secret | Beschreibung |
|--------|--------------|
| `APP_STORE_CONNECT_API_KEY` | API Key (Base64) |
| `APP_STORE_CONNECT_KEY_ID` | Key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID |
| `APPLE_TEAM_ID` | Team ID |
| `APPLE_ID` | Apple-ID (für Notarisierung) |
| `APPLE_CERTIFICATE_BASE64` | Distribution Certificate (P12, Base64) |
| `APPLE_CERTIFICATE_PASSWORD` | P12-Passwort |
| `APPLE_PROVISIONING_PROFILE_BASE64` | Provisioning Profile |

## Lanes

```bash
cd fastlane
bundle install

# Release (Sign + Upload, ohne Review-Einreichung)
bundle exec fastlane mac release

# Direct Download (Developer ID + Notarisierung)
bundle exec fastlane mac notarize
```

## CI-Integration

Optionaler Workflow `.github/workflows/macos-release.yml` (manuell via `workflow_dispatch`):

- Nur wenn alle Secrets gesetzt
- `submit_for_review: false` — Mensch reicht ein

## Metadata

App Store Texte unter `metadata/<app>/de-DE/`:

- `name.txt`, `subtitle.txt`, `description.txt`, `keywords.txt`

Checkliste: `metadata/<app>/RELEASE-CHECKLIST.md`

## Agent-Rolle

Der **Release-SubAgent** (siehe `AGENT-PROMPTS.md`):

1. Füllt Metadata-Templates
2. Prüft RELEASE-CHECKLIST.md
3. Bereitet fastlane-Run vor
4. **Reicht nicht automatisch ein** ohne Nutzer-Freigabe
