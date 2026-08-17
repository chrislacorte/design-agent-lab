# PRD — QuickNote

## Problem

Nutzer brauchen einen schnellen Weg, kurze Notizen auf dem Mac festzuhalten — ohne eine vollwertige Notiz-App zu öffnen.

## Lösung

**QuickNote** — eine minimale Menu-Bar-App mit einem Popover-Textfeld. Ein Klick, tippen, fertig.

## Zielgruppe

- Mac-Nutzer, die häufig kurze Gedanken, Links oder To-dos notieren
- Entwickler und Wissensarbeiter mit Fokus auf Geschwindigkeit

## Kernfeatures (MVP)

| Feature | Beschreibung | Priorität |
|---------|--------------|-----------|
| Menu-Bar-Zugang | Icon in der Top Bar, kein Dock-Icon | P0 |
| Quick-Textfeld | Ein großes Textfeld im Popover | P0 |
| Auto-Save | Text wird bei jeder Änderung gespeichert | P0 |
| Löschen | Button zum Leeren der Notiz | P1 |
| Zeichenzähler | Anzeige der aktuellen Textlänge | P2 |

## User Stories

1. **Als Nutzer** möchte ich per Klick auf das Menu-Bar-Icon sofort tippen können, **damit** ich keine Zeit mit App-Wechseln verliere.
2. **Als Nutzer** möchte ich, dass mein Text nach Neustart erhalten bleibt, **damit** ich nichts verliere.
3. **Als Nutzer** möchte ich die Notiz mit einem Klick löschen können, **damit** ich neu starten kann.

## Monetarisierung

Kostenlos (Pilot). Kein IAP.

## Privacy

- Alle Daten bleiben **lokal** (UserDefaults)
- Keine Netzwerkverbindung
- Keine Analytics
- Privacy Manifest: keine Tracking-Domains

## Erfolgskriterien

- App kompiliert und läuft auf macOS 14+
- CI grün auf GitHub Actions
- Nutzer kann in unter 2 Sekunden eine Notiz öffnen und tippen

## Out of Scope

- Mehrere Notizen / Ordner
- iCloud-Sync
- Markdown-Formatierung
- Tastenkürzel (spätere Version)
