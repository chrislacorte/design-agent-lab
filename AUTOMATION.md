# Automation — Webhook & Ideen-Intake

Dashboard: [cursor.com/automations](https://cursor.com/automations)

---

## Wann Automation sinnvoll ist

- Du lieferst **regelmäßig** neue App-Ideen (Text, Screenshot, Figma-Link)
- `spec/` und `tokens/` sind etabliert
- Pilot-Loop (QuickNote) manuell erfolgreich durchlaufen

---

## Variante A: Webhook — Neue App-Idee

| Einstellung | Wert |
|-------------|------|
| Trigger | Webhook |
| Repo | `mac-app-agent-lab` (dieses Repo) |
| Environment | dein Cloud Environment |
| Memories | An (zusätzlich zu `spec/` + `FEEDBACK.md`) |

### Beispiel-Payload

```json
{
  "appName": "focus-timer",
  "idea": "Menu-Bar Pomodoro Timer mit 25/5 Minuten und sanfter Notification",
  "designUrl": "https://example.com/design.png",
  "appType": "menu-bar"
}
```

### Prompt für Webhook-Run

```
Neue App-Idee per Webhook:

App-Name: {appName}
Idee: {idea}
Design-URL: {designUrl}
App-Typ: {appType}

Du bist der Orchestrator. Lies AGENTS.md und FEEDBACK.md.

Ablauf:
1. Product-SubAgent → prd/{appName}.md + spec/ACCEPTANCE.md
2. Bei neuer App: trage Zusammenfassung in FEEDBACK.md ein, Status „wartet_auf_bestaetigung“
3. Wenn bestätigt oder appType klar: Design → Architect → SwiftUI → QA
4. CI muss grün sein (macos-build.yml)
5. PR erstellen

Committe auf cursor/{appName}-a351.
```

---

## Variante B: Webhook — Feinjustierung (Feedback-Loop)

### Beispiel-Payload

```json
{
  "appName": "quicknote",
  "feedback": "Button 'Löschen' soll rot sein und Bestätigungsdialog zeigen",
  "status": "offen"
}
```

### Prompt

```
Feedback-Iteration per Webhook:

App: {appName}
Feedback: {feedback}

1. Trage Feedback in FEEDBACK.md ein (Status: offen)
2. SwiftUI-SubAgent implementiert Änderungen in apps/{AppName}/
3. QA-SubAgent → CI grün
4. FEEDBACK.md Status auf erledigt
5. Kurze Zusammenfassung für den Nutzer

Committe auf cursor/{appName}-a351.
```

---

## Variante C: Scheduled (Nightly CI-Report)

| Einstellung | Wert |
|-------------|------|
| Trigger | Scheduled — z. B. täglich 8:00 |
| Repo | dieses Repo |

### Prompt

```
Prüfe den CI-Status des letzten Runs auf main und cursor/* Branches.

1. Lies GitHub Actions Status für macos-build.yml
2. Prüfe offene Punkte in spec/ACCEPTANCE.md
3. Prüfe FEEDBACK.md auf Status „offen“
4. Kurzer Report: was grün, was offen, was als Nächstes

Falls FEEDBACK offen und klar umsetzbar: starte Feedback-Loop (Variante B).
Sonst: melde Status und beende.
```

---

## Mac Shortcut als Input-UI (Phase 4)

Kleiner Shortcut auf dem Mac:

1. Fragt nach App-Idee (Text)
2. Optional: Screenshot anhängen
3. POST an Webhook-URL der Cursor Automation

Beispiel mit `curl`:

```bash
curl -X POST "$CURSOR_WEBHOOK_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "appName": "my-idea",
    "idea": "Menu-Bar Clipboard History",
    "designUrl": "",
    "appType": "menu-bar"
  }'
```

---

## Memories vs. Git-Specs

| Mechanismus | Vorteil |
|-------------|---------|
| **spec/ + prd/ + FEEDBACK.md** (Git) | Versioniert, diffbar, teamweit |
| **Memories** (Automation) | Schnelle Präferenzen („User mag abgerundete UI“) |

Beides aktivieren — Git bleibt Quelle der Wahrheit.

---

## Integration mit GitHub Issues

Alternative zum Webhook:

1. Issue-Template `.github/ISSUE_TEMPLATE/app-idea.md`
2. Label `app-idea` triggert Automation (GitHub Integration in Cursor)
3. Agent liest Issue-Body als `{idea}`
