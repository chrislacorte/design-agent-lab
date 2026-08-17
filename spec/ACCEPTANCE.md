# Akzeptanzkriterien — FocusGarden

## Tab 1 — Fokus

- [x] Kreis-Slider setzt Dauer per Drag (5–120 min, 5-min-Schritte)
- [x] Presets 25 / 60 / Individuell funktionieren
- [x] Projekt und optionale Kategorie wählbar vor Start
- [x] Countdown läuft, Pause & Abbrechen möglich
- [x] Abgeschlossene Session speichert Zeit + vergibt Punkte

## Tab 2 — Garten

- [x] Verfügbare Punkte werden angezeigt
- [x] Mindestens 4 kaufbare Items (6 im MVP)
- [x] Item platzieren zieht Punkte ab und persistiert

## Tab 3 — Projekte

- [x] Projekte anlegen, bearbeiten, löschen, sortieren
- [x] Kategorien pro Projekt verwalten
- [x] Gesamtzeit pro Projekt korrekt aggregiert

## Technisch

- [x] SwiftData lokal, kein Netzwerk-Entitlement
- [x] Liquid Glass mit macOS 26 Fallback (`GlassStyles.swift`)
- [x] Unit-Tests: Punkte-Berechnung, Zeit-Formatierung
- [ ] CI grün für Scheme `FocusGarden`
