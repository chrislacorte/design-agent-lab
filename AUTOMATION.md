# Optional: Phase 4 — Tägliche Automation

Erst wenn Phase 2–3 (manuelle Runs) sitzen, lohnt sich Automation. Sonst laufen leere Cron-Jobs ohne Design-Input.

Dashboard: [cursor.com/automations](https://cursor.com/automations)

---

## Wann Automation sinnvoll ist

- Du lieferst **regelmäßig** neues Design-Material (Bild-URL, Issue, Slack-Nachricht)
- `STYLE.md` wächst stabil und du willst wiederkehrende Umsetzungen automatisieren
- Du hast Run 1–2 manuell erfolgreich abgeschlossen

---

## Variante A: Scheduled (Cron)

| Einstellung | Wert |
|-------------|------|
| Trigger | Scheduled — z. B. täglich 9:00 |
| Repo | `design-agent-lab` |
| Environment | dein `design-agent-lab` Cloud Environment |
| Tool **Memories** | An (zusätzlich zu `STYLE.md`) |

**Prompt-Beispiel:**

```
Prüfe, ob ein neues Design-Input vorliegt (Issue, kommentierter Link oder angehängtes Bild in diesem Thread).

Falls ja:
1. Lies STYLE.md und tokens/design-tokens.css
2. Implementiere das Design in showcase/components/YYYY-MM-DD-{name}/
3. Ergänze STYLE.md nur mit neuen Mustern
4. Verlinke in showcase/index.html
5. npm run dev, Screenshot, Commit

Falls kein Input: kurz melden „Kein neues Design — nichts zu tun“ und beenden.
```

> **Empfehlung:** Scheduled Jobs nur mit klarem Input-Kanal (z. B. GitHub Issue mit Label `design-input`). Ohne Input täglich abbrechen lassen.

---

## Variante B: Webhook

| Einstellung | Wert |
|-------------|------|
| Trigger | Webhook |
| Repo | `design-agent-lab` |
| Memories | An |

**Ablauf:**

1. Automation in Cursor anlegen → Webhook-URL kopieren
2. Kleine Web-App, Formular oder Shortcut sendet POST an die Webhook-URL
3. Body enthält z. B. Design-URL und Kurzbriefing

**Beispiel-Payload (Konzept):**

```json
{
  "designUrl": "https://example.com/screens/login-v2.png",
  "name": "login-v2",
  "brief": "Login-Screen, dunkler Modus, gleiche Marke wie bisher"
}
```

**Prompt-Beispiel für Webhook-Run:**

```
Ein neues Design wurde per Webhook übermittelt.

Design-URL: {designUrl}
Komponenten-Name: {name}
Brief: {brief}

Lies STYLE.md und tokens/design-tokens.css. Implementiere unter showcase/components/{heutiges-datum}-{name}/. Ergänze STYLE.md bei Bedarf. Verlinke in showcase/index.html. Dev-Server, Screenshot, Commit.
```

---

## Memories vs. STYLE.md

| Mechanismus | Vorteil |
|-------------|---------|
| **STYLE.md** (Git) | Versioniert, diffbar, teamweit, bleibt die Quelle der Wahrheit |
| **Memories** (Automation) | Schnelle Präferenzen („User mag abgerundete Buttons“) |

**Empfehlung:** Beides aktivieren — Memories für Nuancen, `STYLE.md` für harte Design-Regeln.

---

## Phase 5 (Ausblick): Frontend → App

Gleiches Muster, anderes Ziel:

- **Web:** HTML/CSS → React/Vite in `showcase/`
- **App:** Ordner `mobile/` (React Native / Expo) — Environment braucht ggf. Expo CLI

Stil bleibt in **STYLE.md + tokens/** — unabhängig vom Output-Format.
