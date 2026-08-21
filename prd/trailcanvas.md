# PRD — TrailCanvas

## Vision

Nutzer gehen spazieren. Jede Spur wird als leuchtendes **3D-Kunstwerk** auf einem Globus visualisiert — nicht als permanente Überwachung, sondern als bewusst gespeicherte Erinnerung.

## Zielgruppe

Menschen, die Bewegung kreativ festhalten möchten (Spaziergänge, Urban Exploring, „Walking Art“) — ohne Fitness-Tracker-Dauertracking.

## MVP (dieser Prototyp)

| Feature | Beschreibung |
|---------|--------------|
| Session-Tracking | GPS + Schritte **nur während aktiver Session** |
| 3D-Visualisierung | CesiumJS in WKWebView — leuchtende Polylinien, Extrusion, Bloom |
| Kunstwerk speichern | Nutzer entscheidet explizit, ob eine Spur persistiert wird |
| Galerie | Gespeicherte Spuren als Tages-Kunstwerke |
| Demo-Modus | Simulator-Spur ohne echtes GPS |

## Nicht-Ziele (MVP)

- Hintergrund-Standort / Always-On Tracking
- Cloud-Sync oder Social Feed
- HealthKit-Historie importieren
- Cesium World Terrain (Ion Token) — optional später

## Datenschutz-Prinzipien

1. **Session-only GPS** — kein Tracking außerhalb aktiver Spur
2. **Opt-in Persistenz** — Rohdaten nur nach „Als Kunstwerk speichern“
3. **On-device** — UserDefaults, kein Backend
4. **Löschen** — Kunstwerke jederzeit entfernbar

## Technische Empfehlung (Architektur)

| Bereich | Empfehlung | Begründung |
|---------|------------|------------|
| Standort | `CLLocationManager` When-In-Use | Apple-konform, klarer Consent |
| Schritte | `CMPedometer` (Session) | Kein HealthKit nötig für MVP |
| 3D | **CesiumJS in WKWebView** | Beste Balance: globale 3D-Karten, WebGL-Effekte, schneller Prototyp |
| Persistenz | `UserDefaults` + JSON | Ausreichend für MVP; später SwiftData |
| Alternative 3D | MapKit 3D / SceneKit | Einfacher, aber weniger „Kunstwerk auf Globus“ |

## Akzeptanzkriterien

Siehe [`spec/ACCEPTANCE.md`](../spec/ACCEPTANCE.md) — Abschnitt TrailCanvas.

## App Store

Metadaten unter `metadata/trailcanvas/`. Release erfordert Mac + Apple Developer Account + Signing.
