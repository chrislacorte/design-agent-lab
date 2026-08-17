# Setup — Mac App Agent Lab

Schritt-für-Schritt für Cloud Environment und ersten Agent-Run.

---

## Phase 0: Voraussetzungen

### GitHub mit Cursor verbinden

1. [cursor.com/dashboard/integrations](https://cursor.com/dashboard/integrations) → GitHub
2. Repo-Zugriff für `mac-app-agent-lab` freigeben

### On-Demand & Spend Limit

1. Cloud-Agent-Start: **On-Demand** aktivieren
2. **Spend Limit** setzen (z. B. $20 für Tests)

### Apple Developer (optional, für Release)

- Developer Program aktiv
- Zertifikate für Signing (siehe `fastlane/README.md`)

---

## Phase 1: Cloud Environment

1. [cursor.com/dashboard/cloud-agents](https://cursor.com/dashboard/cloud-agents) → **New Environment**
2. Repo auswählen
3. **Agent-led setup** — installiert SwiftLint (Linux)
4. Snapshot speichern

Bereits im Repo:

```json
{
  "install": "… swiftlint …",
  "start": "echo 'Cloud: codegen only — builds on macOS CI'"
}
```

---

## Phase 2: GitHub Actions aktivieren

1. Repo pushen
2. Unter **Actions** → `macOS Build` Workflow prüfen
3. Erster Run auf `main` sollte QuickNote bauen und testen

---

## Phase 3: Erster Agent-Run

1. Cloud Agent starten mit Prompt aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) (Orchestrator)
2. Oder: Pilot QuickNote ist bereits implementiert — Feedback in [FEEDBACK.md](./FEEDBACK.md) eintragen
3. Agent iteriert → CI grün → PR reviewen

---

## Phase 4: Local Agent (auf deinem Mac)

```bash
git clone <repo>
cd mac-app-agent-lab/apps/QuickNote
open QuickNote.xcodeproj
# Cmd+R — im Simulator / auf dem Mac testen
```

Local Agent nutzen für:
- Simulator-Tests
- Signing & Notarisierung
- App Store Upload

---

## Phase 5: Automation

Siehe [AUTOMATION.md](./AUTOMATION.md) für Webhook und Scheduled Runs.
