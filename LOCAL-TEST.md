# Lokaler Agent-Test (ohne GitHub)

Dieser Test nutzt den **Local Agent** in Cursor — kein Cloud Agent, kein GitHub nötig.

## In 3 Minuten starten

1. **Ordner öffnen:** `File → Open Folder` → `/Users/designmachine/WebApps2026/design-agent-lab`

2. **Agent-Modus:** Chat öffnen, Modus **Agent** (nicht Ask, nicht Plan)

3. **Runtime:** Dropdown unter dem Input auf **Local** stellen (nicht Cloud)

4. **Prompt einfügen:** Inhalt aus [PROMPT-LOCAL-TEST.txt](./PROMPT-LOCAL-TEST.txt) kopieren und senden

5. **Ergebnis prüfen:**
   ```bash
   npm run dev
   ```
   Browser: [http://localhost:5173/showcase/](http://localhost:5173/showcase/)

## Was du beobachten solltest

- Agent liest/schreibt Dateien (`STYLE.md`, `showcase/`, `tokens/`)
- Terminal-Befehle (`npm run dev`) — ggf. Freigabe klicken
- Am Ende: neue Komponente in der Galerie, aktualisierte `STYLE.md`

## Run 0 vs. Cloud

| | Local (dieser Test) | Cloud |
|---|---|---|
| GitHub | Nein | Ja |
| PC online | Ja | Nein |
| Ergebnis | Dateien lokal | Branch/PR |
| Screenshots | Du im Browser | Agent-Artefakte |

## Nächste Schritte

- **Run 1:** Design-Bild anhängen → [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) Run 1
- **Cloud:** GitHub verbinden → [SETUP.md](./SETUP.md)
