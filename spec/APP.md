# App-Spezifikation — FocusGarden

## App-Typ

**Vollwertige Mac-App** (`WindowGroup`, Dock-Icon)

- Hauptfenster mit `TabView` (3 Tabs)
- Mindestfenster: 900×640 pt

## Zielplattform

| Eigenschaft | Wert |
|-------------|------|
| Plattform | macOS |
| Mindestversion | macOS 15.0 (SwiftData) |
| Liquid Glass | macOS 26+ mit Material-Fallback |
| Sprache UI | Deutsch |
| Distribution | Mac App Store (Ziel) |

## Architektur

```
FocusGarden/
├── FocusGardenApp.swift       # @main, WindowGroup, SwiftData container
├── MainTabView.swift          # TabView: Fokus, Garten, Projekte
├── Models/                    # SwiftData @Model
│   ├── Project.swift
│   ├── Category.swift
│   ├── FocusSession.swift
│   ├── GardenItem.swift
│   └── AppSettings.swift
├── Services/
│   ├── PointsCalculator.swift
│   └── TimeFormatting.swift
├── Views/
│   ├── Focus/FocusTabView.swift
│   ├── Focus/CircularTimerView.swift
│   ├── Garden/GardenTabView.swift
│   └── Projects/ProjectsTabView.swift
├── Components/
│   └── GlassStyles.swift    # Liquid Glass + Fallback
└── DesignTokens/
```

## Design

- **Liquid Glass** auf macOS 26: `glassEffect`, `GlassEffectContainer`, `.buttonStyle(.glass)`
- Fallback: `.ultraThinMaterial` auf macOS 15–25
- Native `TabView`, SF Symbols, system adaptive colors

## Entitlements

- App Sandbox: aktiv
- Netzwerk: nicht benötigt

## Verwandte Dateien

- PRD: [`prd/focusgarden.md`](../prd/focusgarden.md)
- Akzeptanzkriterien: [`spec/ACCEPTANCE.md`](./ACCEPTANCE.md)
