# Akzeptanzkriterien — StillMind (Meditations-App)

Definition of Done für die Beispiel-Meditations-App.

## Funktional

- [x] Nutzer kann Dauer wählen: 3, 5, 10 oder 15 Minuten
- [x] Start startet Countdown; verbleibende Zeit wird als MM:SS angezeigt
- [x] Pause stoppt den Timer; Fortsetzen läuft weiter
- [x] Zurücksetzen setzt Timer auf gewählte Dauer zurück
- [x] Bei 0:00 erscheint Abschluss-Hinweis; Session-Zähler +1
- [x] Abgeschlossene Sessions werden lokal persistiert

## UI / Design

- [x] Kreisförmiger Fortschrittsring zeigt verbleibende Zeit
- [x] Ruhige Meditations-Farbpalette (Indigo/Violett)
- [x] Dark Mode unterstützt
- [x] Safe Area respektiert
- [x] Accessibility-Labels auf Steuerungs-Buttons

## Technisch

- [ ] Kompiliert auf `macos-latest` via GitHub Actions (iOS Simulator)
- [x] Unit-Tests für Timer-Engine und SessionStore
- [x] `PrivacyInfo.xcprivacy` für UserDefaults
- [x] Deployment Target iOS 16.0

## Security

- [x] Security-Review in `spec/security-reviews/stillmind.md` — **bestanden**
- [x] Local-first, kein Login, kein Netzwerk
- [x] Keine Hardcoded Secrets
- [x] UserDefaults nur für unkritische Statistik
- [x] Keine PII in Logs

## Agent-Loop (Beispiel)

- [x] PRD in `prd/stillmind.md`
- [x] `spec/APP.md` aktualisiert
- [x] App unter `apps/StillMind/`

## Release (optional)

- [ ] App Store Metadata in `metadata/stillmind/`
- [ ] Screenshots 6.7" iPhone
