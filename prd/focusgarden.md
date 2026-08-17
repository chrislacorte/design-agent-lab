# PRD — FocusGarden

## Problem

Fokusarbeit auf dem Mac ist oft unsichtbar — Timer-Apps motivieren nicht langfristig, und Projekt-Zeiten gehen in der Übersicht verloren.

## Lösung

**FocusGarden** — ein lokaler Fokus-Timer, der abgeschlossene Sessions in Punkte umwandelt. Mit Punkten baut der Nutzer einen virtuellen Garten auf. Projekte und Kategorien (Hashtags) strukturieren die Zeiterfassung.

## Zielgruppe

- Wissensarbeiter, Freelancer, Studierende
- Nutzer, die Gamification + klare Projekt-Übersicht wollen
- macOS-Nutzer mit Fokus auf lokale Daten (kein Cloud-Zwang)

## Kernfeatures (MVP)

| Feature | Beschreibung | Priorität |
|---------|--------------|-----------|
| Kreis-Timer | Drag am Ring, 5–120 min, Presets 25/60/Individuell | P0 |
| Projekt + Kategorie | Vor Session wählen; Kategorien pro Projekt | P0 |
| Countdown | Start, Pause, Abbrechen | P0 |
| Punkte | 1 Punkt pro volle Minute bei abgeschlossener Session | P0 |
| Garten | 2D-Gitter, Items kaufen und platzieren | P0 |
| Projekt-Übersicht | Gesamtzeit, Sessions, Kategorie-Breakdown | P0 |
| CRUD Projekte/Kategorien | Anlegen, bearbeiten, löschen, sortieren | P1 |

## User Stories

1. **Als Nutzer** möchte ich die Timer-Dauer per Kreis-Slider einstellen, **damit** ich intuitiv fokussieren kann.
2. **Als Nutzer** möchte ich ein Projekt und optional eine Kategorie wählen, **damit** meine Zeit korrekt zugeordnet wird.
3. **Als Nutzer** möchte ich nach einer Session Punkte erhalten, **damit** ich motiviert bleibe.
4. **Als Nutzer** möchte ich Punkte im Garten ausgeben, **damit** ich meinen Fortschritt visualisiere.
5. **Als Nutzer** möchte ich alle Projekte mit investierter Zeit sehen, **damit** ich meine Arbeit überblicken kann.

## Punkte-Logik

| Ereignis | Punkte |
|----------|--------|
| Session vollständig abgeschlossen | 1 Punkt pro volle Minute |
| Session abgebrochen | 0 Punkte |
| Gras platzieren | 5 |
| Blume platzieren | 10 |
| Busch platzieren | 25 |
| Baum platzieren | 50 |
| Stein platzieren | 15 |
| Brunnen platzieren | 100 |

## Privacy

- Alle Daten lokal (SwiftData)
- Keine Netzwerkverbindung
- Keine Analytics

## Out of Scope

- iCloud / CloudKit Sync
- Benachrichtigungen
- 3D-Garten / SpriteKit
- Login / Backend
- Charts über Tab 3 hinaus
