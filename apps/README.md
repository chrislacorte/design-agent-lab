# Apps — iOS Projekte

Jede App lebt in einem eigenen Ordner mit Xcode-Projekt.

| App | Pfad | Deployment | Status |
|-----|------|------------|--------|
| QuickNoteIOS | `apps/QuickNoteIOS/` | iOS 16.0 | Pilot |
| TrailCanvas | `apps/TrailCanvas/` | iOS 16.0 | MVP — Walk → 3D Art |

## Neues App-Scaffold (Architect-SubAgent)

1. Kopiere Struktur von `QuickNoteIOS/` als Template
2. Passe `PRODUCT_BUNDLE_IDENTIFIER` an: `com.iosappagentlab.{AppName}`
3. Ergänze Scheme in `.github/workflows/ios-build.yml`
4. Dokumentiere in `spec/APP.md` und `prd/{app}.md`

## Lokal bauen (Mac)

```bash
cd apps/QuickNoteIOS
xcodebuild -scheme QuickNoteIOS \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build test
```
