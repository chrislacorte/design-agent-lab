# App Store Konformität — Checkliste

Agents müssen diese Punkte vor Release und bei größeren Features prüfen.

## Pflicht-Artefakte

| Artefakt | Pfad | Zweck |
|----------|------|-------|
| Privacy Manifest | `apps/<App>/<App>/PrivacyInfo.xcprivacy` | Required Reason APIs (Apple) |
| Info.plist | `apps/<App>/<App>/Info.plist` | Bundle-Metadaten, Usage Descriptions |
| App Icon | `Assets.xcassets/AppIcon.appiconset/` | Alle erforderlichen Größen |
| Metadaten | `metadata/<app>/` | Name, Beschreibung, Keywords |

## Privacy Manifest — häufige APIs

| API-Kategorie | Reason Code | Beispiel |
|---------------|-------------|----------|
| UserDefaults | `CA92.1` | Lokale Einstellungen, Notizen |
| File timestamp | `C617.1` | Cache-Verwaltung |
| Disk space | `E174.1` | Speicher-Warnung |

Bei jeder neuen System-API: Manifest ergänzen **bevor** PR gemergt wird.

## Info.plist — Usage Descriptions

Wenn die App Berechtigungen nutzt, **deutsche** Beschreibungen hinzufügen:

| Key | Wann |
|-----|------|
| `NSCameraUsageDescription` | Kamera |
| `NSPhotoLibraryUsageDescription` | Fotos lesen |
| `NSMicrophoneUsageDescription` | Mikrofon |
| `NSLocationWhenInUseUsageDescription` | Standort |
| `NSUserTrackingUsageDescription` | ATT / Tracking |

Ohne Berechtigung: keine Keys setzen.

## Human Interface Guidelines

- Native Patterns: `NavigationStack`, `TabView`, `List`, `.toolbar`
- SF Symbols statt Custom-Icons wo möglich
- Dynamic Type unterstützen (keine festen Font-Größen ohne `.font(.body)`-Skalierung)
- VoiceOver: `.accessibilityLabel` auf interaktiven Elementen
- Dark Mode: system adaptive colors (`Color.primary`, `Color(.systemBackground)`)

## Review-Risiken vermeiden

- Keine Placeholder-Texte („Lorem ipsum“, „Coming soon“ als einziger Inhalt)
- Keine broken Links oder leere Screens
- Login nur wenn nötig; Gast-Modus oder Demo-Daten anbieten
- In-App-Käufe: StoreKit korrekt implementieren
- Keine Hotlinks zu externen Zahlungsseiten für digitale Güter

## Release-Workflow

1. QA: CI grün auf `ios-build.yml`
2. **Security: Review bestanden** in `spec/security-reviews/{app}.md`
3. Release-SubAgent: `metadata/<app>/` ausfüllen
4. Local Agent / fastlane: Archive + Upload zu TestFlight
5. **Menschlich:** App Store Connect Review einreichen

Siehe auch: [`spec/SECURITY.md`](./SECURITY.md) · [`metadata/quicknote-ios/RELEASE-CHECKLIST.md`](../metadata/quicknote-ios/RELEASE-CHECKLIST.md)
