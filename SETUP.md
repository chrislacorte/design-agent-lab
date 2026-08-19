# Setup-Checkliste: iOS App Agent Lab

Schritt-für-Schritt-Anleitung für Phase 0–3. Schritte mit **[NUR DU]** musst du im Cursor Dashboard oder auf GitHub/Apple erledigen.

---

## Phase 0: Voraussetzungen (~15 Min.)

### [NUR DU] GitHub mit Cursor verbinden

1. Öffne [cursor.com/dashboard/integrations](https://cursor.com/dashboard/integrations)
2. **GitHub** installieren und Zugriff erlauben
3. Repo-Zugriff für `design-agent-lab` freigeben

### [NUR DU] Apple Developer Account

Für App-Store-Submission (Phase 3):

1. [Apple Developer Program](https://developer.apple.com/programs/) ($99/Jahr)
2. App-ID anlegen: `com.iosappagentlab.{AppName}`
3. Optional: Zertifikate als GitHub Secrets → [`spec/BUILD-SURFACE.md`](spec/BUILD-SURFACE.md)

### [NUR DU] On-Demand & Spend Limit

1. Beim ersten Cloud-Agent-Start: **On-Demand** aktivieren
2. **Spend Limit** setzen (z. B. **$10–20** für Tests)

### [NUR DU] Figma MCP (optional, empfohlen)

Für Design→Code aus Figma-Files:

1. Figma MCP in Cursor aktivieren und authentifizieren
2. Figma-Links in `design/figma-links.md` eintragen

---

## Phase 1: Cloud Environment (~10–20 Min.)

### [NUR DU] Environment erstellen

1. Öffne [cursor.com/dashboard/cloud-agents](https://cursor.com/dashboard/cloud-agents)
2. **New Environment** → Repo **`design-agent-lab`**
3. **Agent-led setup** wählen
4. Snapshot speichern nach Verifizierung

### Bereits im Repo

`.cursor/environment.json`:

```json
{
  "install": "npm install"
}
```

Der Cloud Agent schreibt SwiftUI-Code auf Linux; **Build & Test** laufen auf GitHub Actions (`macos-latest`).

---

## Phase 2: Erster Cloud-Agent-Run

### [NUR DU] Run starten

1. Öffne [cursor.com/agents](https://cursor.com/agents)
2. Prompt aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) **Orchestrator — Neue App-Idee** kopieren
3. Deine App-Idee einfügen
4. Optional: Figma-Link + Screenshots anhängen
5. Einstellungen:
   - **Environment:** dein Cloud Environment
   - **Modell:** Composer 2.5 oder stärker für komplexe Apps
   - **Branch:** `cursor/<app-name>-77af`

### Was der Agent macht

1. **Product** → `prd/{app}.md`
2. **Design** → `tokens/*.swift` (+ Figma wenn vorhanden)
3. **Architect** → Xcode-Projekt in `apps/`
4. **SwiftUI** → Implementierung
5. **QA** → wartet auf grünes `ios-build.yml`

### Was du beobachten solltest

- [ ] PR oder Branch mit Swift-Code
- [ ] GitHub Actions: iOS Build grün
- [ ] `spec/ACCEPTANCE.md` Checkboxen aktualisiert
- [ ] Summary + Screenshots (falls Local Agent)

---

## Phase 3: Iteration (Feinjustierung)

### Feedback eintragen

Bearbeite [`FEEDBACK.md`](./FEEDBACK.md):

```markdown
## 2026-08-19 — Button grün machen

**Status:** offen
**Priorität:** mittel

**Änderungen:**
- Primary Button Hintergrund grün statt blau
- Mehr Padding unten

**Design-Referenz:** Screenshot angehängt
```

### [NUR DU] Iteration-Bot starten

Prompt: [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) → **5. Iteration-Bot**

Der Bot liest nur offene FEEDBACK-Einträge — kein voller Neubau.

---

## Phase 4: Local Agent (Mac)

Für Simulator, Screenshots, TestFlight:

1. Repo auf Mac klonen
2. `apps/QuickNoteIOS/QuickNoteIOS.xcodeproj` in Xcode öffnen
3. Local Agent in Cursor Desktop nutzen
4. Signing in Xcode → Team auswählen
5. Product → Archive → TestFlight

---

## Erfolgskriterien

- [ ] GitHub mit Cursor verbunden
- [ ] Cloud Environment erstellt
- [ ] Run 1: PR + iOS CI grün
- [ ] FEEDBACK-Loop mit Iteration-Bot getestet
- [ ] Optional: Figma-Design → SwiftUI umgesetzt
- [ ] Optional: TestFlight-Build hochgeladen

---

## Kosten (Orientierung)

- 2–3 Cloud-Agent-Runs mit Composer 2.5: oft innerhalb Pro-Inklusiv
- GitHub Actions macOS-Minuten: Free Tier für private Repos begrenzt — beobachten
- Apple Developer: $99/Jahr (nur für App Store)
