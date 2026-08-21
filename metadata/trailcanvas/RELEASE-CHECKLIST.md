# TrailCanvas — App Store Release

## Voraussetzungen (nur auf Mac)

1. Apple Developer Program ($99/Jahr)
2. Xcode mit deiner Team ID
3. App Store Connect App angelegt (Bundle ID: `com.iosappagentlab.TrailCanvas`)

## Schritte

1. In Xcode: `apps/TrailCanvas/TrailCanvas.xcodeproj` öffnen
2. Signing & Capabilities → Team auswählen
3. Simulator testen: Demo-Spur → Kunstwerk speichern → Galerie
4. Auf echtem Gerät mit GPS testen
5. Archive → Distribute App → TestFlight

## fastlane (optional)

```bash
cd fastlane
bundle install
APP_SCHEME=TrailCanvas bundle exec fastlane beta
```

Secrets in GitHub: `APP_STORE_CONNECT_API_KEY`, `MATCH_PASSWORD`, Team ID.

## Review-Hinweise

- In App Review Notes erklären: Standort nur During-Use, Session-basiert
- Demo-Account nicht nötig (kein Login)
- Screenshots: Spur-Tab, 3D-Vorschau, Galerie
