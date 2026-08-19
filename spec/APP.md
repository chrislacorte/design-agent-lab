# App-Spezifikation — QuickNoteIOS (Pilot)

## App-Typ

**Single-Screen App** (`NavigationStack`)

- Eine Hauptansicht mit Texteditor
- Navigation Bar mit Titel und Zeichenzähler

## Zielplattform

| Eigenschaft | Wert |
|-------------|------|
| Plattform | iOS (iPhone + iPad) |
| Mindestversion | iOS 16.0 |
| Sprache UI | Deutsch (primär) |
| Distribution | App Store (Ziel) |
| Orientierung | Portrait (primär), iPad auch Landscape |

## Architektur

```
QuickNoteIOS/
├── QuickNoteIOSApp.swift    # @main, WindowGroup
├── ContentView.swift        # Haupt-UI
├── QuickNoteViewModel.swift
├── Models/Note.swift
├── Services/NoteStore.swift # UserDefaults-Persistenz
└── DesignTokens/            # Spiegelt tokens/ (vom Design-Agent gepflegt)
```

## Entitlements

- Keine speziellen Entitlements für Pilot (rein offline, UserDefaults)
- App Sandbox implizit über App Store Distribution

## Nicht-Ziele (Pilot)

- iCloud-Sync
- Widgets / Live Activities
- Mehrere Notizen
- Login / Backend
- Push Notifications

## Verwandte Dateien

- PRD: [`prd/quicknote-ios.md`](../prd/quicknote-ios.md)
- Akzeptanzkriterien: [`spec/ACCEPTANCE.md`](./ACCEPTANCE.md)
- Design-Tokens: [`tokens/`](../tokens/)
- App Store: [`spec/APP-STORE.md`](./APP-STORE.md)
