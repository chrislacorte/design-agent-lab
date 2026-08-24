# Design Agent Lab

Ein Test-Setup für **Cursor Cloud Agents**: Du gibst Design-Vorgaben (Bild oder Text), der Agent hält deinen Stil in `STYLE.md` fest und setzt wiederholt Frontend-Komponenten im Showcase um — nachvollziehbar in Git, nicht als Black Box.

## Clover Planet

iOS meadow-planet game (SwiftUI + RealityKit): see [CloverPlanet/README.md](./CloverPlanet/README.md).

## Was der Agent macht

1. Liest `STYLE.md` und `tokens/design-tokens.css`
2. Implementiert dein neues Design in `showcase/components/`
3. Ergänzt `STYLE.md` nur mit **neuen, wiedererkennbaren Mustern**
4. Verlinkt die Komponente in `showcase/index.html`
5. Startet den Dev-Server, macht Screenshots und liefert einen Branch oder PR

## Schnellstart

| Schritt | Dokument |
|---------|----------|
| **Ohne GitHub — Local Agent testen** | [LOCAL-TEST.md](./LOCAL-TEST.md) |
| GitHub, Cloud Environment, Cloud Runs | [SETUP.md](./SETUP.md) |
| Copy-Paste-Prompts für Run 1–3 | [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) |
| Optional: tägliche Automation | [AUTOMATION.md](./AUTOMATION.md) |

## Projektstruktur

```
design-agent-lab/
├── STYLE.md              # Wachsendes Stil-Profil (vom Agent gepflegt)
├── showcase/
│   ├── index.html        # Galerie aller Umsetzungen
│   └── components/       # Jede Aufgabe = neuer Ordner (YYYY-MM-DD-name/)
├── tokens/
│   └── design-tokens.css # CSS-Variablen aus deinem Stil
└── .cursor/
    └── environment.json  # Cloud-VM: npm install beim Start
```

## Lokal starten

```bash
npm install
npm run dev
```

Öffne [http://localhost:5173/showcase/](http://localhost:5173/showcase/) — zunächst mit leerem Zustand „Noch keine Komponenten“.

## Nächste Schritte

1. GitHub mit Cursor verbinden und dieses Repo pushen → siehe [SETUP.md](./SETUP.md) Phase 0
2. Cloud Environment anlegen → [SETUP.md](./SETUP.md) Phase 1
3. Ersten Cloud-Agent-Run starten → [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) Run 1
