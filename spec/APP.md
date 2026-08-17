# App-Spezifikation — QuickNote (Pilot)

## App-Typ

**Menu-Bar-App** (`MenuBarExtra`)

- Erscheint nur in der macOS-Menüleiste (Top Bar)
- Kein Dock-Icon (`LSUIElement = true`)
- Kompakte Popover-UI

## Zielplattform

| Eigenschaft | Wert |
|-------------|------|
| Plattform | macOS |
| Mindestversion | macOS 14.0 (Sonoma) |
| Sprache UI | Deutsch (primär) |
| Distribution | Mac App Store (Ziel) |

## Architektur

```
QuickNote/
├── QuickNoteApp.swift      # @main, MenuBarExtra
├── ContentView.swift       # Popover-UI
├── QuickNoteViewModel.swift
├── Models/Note.swift
├── Services/NoteStore.swift  # UserDefaults-Persistenz
└── DesignTokens/           # Spiegelt tokens/ (vom Design-Agent gepflegt)
```

## Entitlements

- App Sandbox: **aktiv**
- User Selected Files: nicht benötigt (Pilot)
- Netzwerk: nicht benötigt (rein offline)

## Nicht-Ziele (Pilot)

- iCloud-Sync
- Rich Text / Markdown
- Mehrere Notizen (nur eine Quick-Note)
- Login / Backend

## Verwandte Dateien

- PRD: [`prd/quicknote.md`](../prd/quicknote.md)
- Akzeptanzkriterien: [`spec/ACCEPTANCE.md`](./ACCEPTANCE.md)
- Design-Tokens: [`tokens/`](../tokens/)
