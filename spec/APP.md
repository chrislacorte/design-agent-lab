# App-Spezifikation — TrailCanvas

## App-Typ

**Tab-App** (`TabView`) mit zwei Tabs:

1. **Spur** — Session starten/stoppen, Live-Stats
2. **Galerie** — gespeicherte 3D-Kunstwerke

## Zielplattform

| Eigenschaft | Wert |
|-------------|------|
| Plattform | iOS (iPhone + iPad) |
| Mindestversion | iOS 16.0 |
| Sprache UI | Deutsch |
| Distribution | App Store (Ziel) |

## Architektur

```
TrailCanvas/
├── TrailCanvasApp.swift
├── ContentView.swift              # TabView
├── ViewModels/
│   ├── WalkViewModel.swift        # Session lifecycle
│   └── GalleryViewModel.swift
├── Services/
│   ├── LocationTracker.swift      # CoreLocation (session-only)
│   ├── StepCounter.swift          # CMPedometer
│   └── WalkStore.swift            # UserDefaults persistence
├── Views/
│   ├── WalkView.swift
│   ├── GalleryView.swift
│   ├── ArtworkPreviewView.swift
│   └── CesiumArtView.swift        # WKWebView bridge
├── Models/
│   ├── WalkSession.swift
│   └── TrackPoint.swift
└── Resources/
    └── cesium-viewer.html         # CesiumJS renderer
```

## Entitlements & Berechtigungen

| Berechtigung | Key | Nutzung |
|--------------|-----|---------|
| Standort (When In Use) | `NSLocationWhenInUseUsageDescription` | Nur während aktiver Spur |
| Bewegung | `NSMotionUsageDescription` | Schrittzählung via CMPedometer |

Kein `UIBackgroundModes: location`.

## Verwandte Dateien

- PRD: [`prd/trailcanvas.md`](../prd/trailcanvas.md)
- Web-Prototyp: [`showcase/components/2026-08-21-trailcanvas/`](../showcase/components/2026-08-21-trailcanvas/)
