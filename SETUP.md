# Setup-Checkliste: Design Agent Lab

Schritt-für-Schritt-Anleitung für Phase 0–3. Schritte mit **[NUR DU]** musst du im Cursor Dashboard oder auf GitHub erledigen — der Agent kann sie nicht für dich ausführen.

---

## Phase 0: Voraussetzungen (~15 Min.)

### [NUR DU] GitHub mit Cursor verbinden

1. Öffne [cursor.com/dashboard/integrations](https://cursor.com/dashboard/integrations)
2. **GitHub** installieren und Zugriff auf dein Konto erlauben
3. Repo-Zugriff für ein **neues privates Repo** `design-agent-lab` freigeben

### [NUR DU] On-Demand & Spend Limit

1. Beim ersten Cloud-Agent-Start: **On-Demand** aktivieren
2. **Spend Limit** setzen (z. B. **$10–20** für Tests)

### [NUR DU] Pro-Plan

Cloud Agents sind auf bezahlten Plänen verfügbar (Pro reicht).

### [NUR DU] GitHub-Repo anlegen & pushen

1. Auf GitHub ein **privates** Repo `design-agent-lab` anlegen (leer oder mit README)
2. Lokal pushen:

```bash
cd /Users/designmachine/WebApps2026/design-agent-lab
git remote add origin git@github.com:DEIN-USER/design-agent-lab.git
git push -u origin main
```

> Ersetze `DEIN-USER` durch deinen GitHub-Benutzernamen.

---

## Phase 1: Cloud Environment (~10–20 Min.)

### [NUR DU] Environment erstellen

1. Öffne [cursor.com/dashboard/cloud-agents](https://cursor.com/dashboard/cloud-agents)
2. **New Environment** klicken
3. Repo **`design-agent-lab`** auswählen
4. **Agent-led setup** wählen (Cursor richtet Node/npm ein)
5. Snapshot speichern, wenn der Agent die Umgebung verifiziert hat

### Bereits im Repo (vom Scaffold)

Die Datei `.cursor/environment.json` enthält:

```json
{
  "install": "npm install"
}
```

Damit führt der Cloud Agent bei jedem Start `npm install` aus und kann `npm run dev` nutzen.

**Optional:** Nach dem ersten erfolgreichen Setup die Snapshot-ID aus dem Dashboard in `environment.json` eintragen — dann starten zukünftige Agents schneller.

---

## Phase 2: Erster manueller Testlauf

### [NUR DU] Run starten

1. Öffne [cursor.com/agents](https://cursor.com/agents) oder Cursor Desktop → Dropdown **Cloud**
2. Prompt aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) **Run 1** kopieren
3. **1 Design-Bild** anhängen (Figma, Sketch, Foto, Dribbble …)
4. Einstellungen:
   - **Environment:** `design-agent-lab`
   - **Modell:** Composer 2.5 (günstig für UI-Tests)
   - **Branch:** neuer `cursor/...`-Branch (Standard)
   - Optional: **autoCreatePR: true**

### Was du beobachten solltest

- [ ] Agent klont Repo, liest/schreibt Dateien, führt Shell-Befehle aus
- [ ] Am Ende: **PR oder Branch**, **Summary**, **Screenshots/Video**
- [ ] In GitHub: Diff in `STYLE.md`, `tokens/design-tokens.css`, `showcase/`
- [ ] Neue Komponente unter `showcase/components/YYYY-MM-DD-login/` (oder ähnlich)
- [ ] `showcase/index.html` verlinkt die Komponente

---

## Phase 3: Zweiter Lauf („Lernen“ zeigen)

### [NUR DU] Run 2 starten

1. Gleichen Agent per Follow-up **oder** neuen Run starten
2. **Zweites Design-Bild** anhängen (anderer Screen, gleiche Marke)
3. Prompt aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) **Run 2** verwenden

### Was du beobachten solltest

- [ ] Agent liest bestehende `STYLE.md` und nutzt vorhandene Tokens
- [ ] Run 2 erfindet Farben/Typo nicht komplett neu
- [ ] `STYLE.md` wird nur ergänzt, wenn das neue Design **neue Regeln** liefert
- [ ] Git-Diff zeigt Wiederverwendung vs. Ergänzungen

### Optional: Run 3 (nur Text)

Prompt **Run 3** aus [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) — kein Bild, nur Text wie „Button wie letztes Mal, aber grün“. Zeigt, ob der Agent Repo-Kontext versteht.

---

## Erfolgskriterien

- [ ] GitHub mit Cursor verbunden
- [ ] Cloud Environment für Repo erstellt
- [ ] Run 1: Branch/PR + sichtbare UI + befüllte `STYLE.md`
- [ ] Run 2: Bestehender Stil wird erkennbar weiterverwendet
- [ ] Screenshots/Artefakte ohne lokalen Checkout angesehen
- [ ] Optional: Run 3 nur mit Text erfolgreich

---

## Kosten (Orientierung)

- **2–3 manuelle Runs** mit Composer 2.5: oft innerhalb Pro-Inklusiv oder wenige Dollar
- Environment-Setup: erste Runs teils promotional kostenlos
- Spend Limit als Sicherheitsnetz behalten
