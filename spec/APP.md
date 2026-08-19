# App-Spezifikation — StillMind (Meditations-App)

## App-Typ

**Single-Screen App** (`NavigationStack`)

- Eine Hauptansicht mit Timer, Dauer-Auswahl und Steuerung
- Kein Tab-Bar nötig für MVP

## Zielplattform

| Eigenschaft | Wert |
|-------------|------|
| Plattform | iOS (iPhone + iPad) |
| Mindestversion | iOS 16.0 |
| Sprache UI | Deutsch (primär) |
| Distribution | App Store (Ziel) |
| Orientierung | Portrait (primär) |

## Architektur

```
StillMind/
├── StillMindApp.swift           # @main, WindowGroup
├── ContentView.swift            # Haupt-Layout
├── ViewModels/
│   └── MeditationViewModel.swift
├── Views/
│   ├── CircularTimerView.swift  # Fortschrittsring + Zeit
│   └── DurationPickerView.swift # 3/5/10/15 Min.
├── Models/
│   └── MeditationSession.swift
├── Services/
│   ├── MeditationTimerEngine.swift  # Testbare Timer-Logik
│   └── SessionStore.swift
└── DesignTokens/
```

## Design

- Hintergrund: sanfter Gradient (Indigo → Violett, dark-mode-adaptiv)
- Akzent: Teal/Mint für Start-Button
- Timer-Ring: animierter `Circle().trim()` Fortschritt
- Typografie: `.rounded` für Timer-Zahlen

## Entitlements

- Keine speziellen Entitlements (offline, keine Berechtigungen)

## Verwandte Dateien

- PRD: [`prd/stillmind.md`](../prd/stillmind.md)
- Akzeptanzkriterien: [`spec/ACCEPTANCE.md`](./ACCEPTANCE.md)
