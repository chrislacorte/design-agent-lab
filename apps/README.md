# Apps

Jede App-Idee wird als eigenes Xcode-Projekt unter `apps/<name>/` angelegt.

## Pilot

| App | Typ | Pfad |
|-----|-----|------|
| QuickNote | Menu-Bar-App | [`QuickNote/`](QuickNote/) |

## Neue App anlegen

Der Architect-SubAgent scaffolde basierend auf `apps/QuickNote/` als Template.

1. `spec/APP.md` — App-Typ dokumentieren
2. `prd/<name>.md` — Anforderungen
3. `apps/<name>/` — Xcode-Projekt
4. `.github/workflows/macos-build.yml` — Scheme ergänzen (oder Matrix)
