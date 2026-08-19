# PRD — StillMind (Meditations-App)

## Problem

Viele Menschen möchten täglich meditieren, aber komplexe Apps mit Accounts, Abos und vielen Features überfordern den Einstieg.

## Lösung

**StillMind** — eine minimalistische Meditations-App mit Timer, ruhiger UI und lokaler Statistik. Ein Tippen genügt, um loszulegen.

## Zielgruppe

- iPhone-Nutzer ab iOS 16
- Einsteiger in Meditation und Achtsamkeit
- Menschen, die einen einfachen Timer ohne Ablenkung suchen

## Kernfeatures (MVP)

1. **Meditations-Timer** — Countdown mit visuellem Fortschrittsring
2. **Dauer wählen** — 3, 5, 10 oder 15 Minuten
3. **Steuerung** — Start, Pause, Zurücksetzen
4. **Abschluss** — Sanfte Bestätigung wenn die Session fertig ist
5. **Statistik** — Anzahl abgeschlossener Sessions (lokal gespeichert)

## User Stories

| Als … | möchte ich … | damit … |
|-------|--------------|---------|
| Nutzer | eine Dauer wählen | ich flexibel bin |
| Nutzer | den Timer starten | ich meditieren kann |
| Nutzer | pausieren können | ich unterbrechen kann ohne neu zu starten |
| Nutzer | sehen wie viele Sessions ich geschafft habe | ich motiviert bleibe |

## Privacy

- Keine Netzwerk-Anfragen
- Keine Analytics
- Speicherung: UserDefaults (Session-Zähler, letzte Dauer)
- Privacy Manifest: UserDefaults / CA92.1

## Security & Datenspeicherung

| Eigenschaft | Wert |
|-------------|------|
| Local-first | ja |
| Login | nein |
| Netzwerk | nein |
| Speicher | UserDefaults (unkritische Statistik) |
| API Keys | keine |

Security-Review: [`spec/security-reviews/stillmind.md`](../spec/security-reviews/stillmind.md)

## Out of Scope (v1)

- Geführte Meditationen / Audio
- Hintergrundmusik
- Apple Health Integration
- Widgets / Live Activities
- Account / Cloud Sync
- Abo / In-App-Käufe

## Design

- Ruhige Farbpalette: Indigo/Violett-Töne, weiche Verläufe
- Große, lesbare Timer-Anzeige (MM:SS)
- Kreisförmiger Fortschrittsring
- SF Symbol `leaf.fill` als App-Metapher
- Dark Mode nativ unterstützt

## Erfolgskriterien

- CI grün auf iOS Simulator
- Timer zählt korrekt runter und stoppt bei 0
- Session-Zähler erhöht sich nach Abschluss
- App Store Checkliste erfüllt
