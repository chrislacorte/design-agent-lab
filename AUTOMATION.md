# Automation — iOS App Agent Lab

Cursor Automations für wiederkehrende App-Ideen und Iterationen.

Dashboard: [cursor.com/automations](https://cursor.com/automations)

---

## Wann Automation sinnvoll ist

- Du lieferst **regelmäßig** neue App-Ideen oder Design-Updates
- `FEEDBACK.md` und `prd/` wachsen stabil
- Du hast mindestens einen manuellen Orchestrator-Run erfolgreich abgeschlossen

---

## Variante A: Neue App-Idee (Webhook)

| Einstellung | Wert |
|-------------|------|
| Trigger | Webhook |
| Repo | `design-agent-lab` |
| Environment | dein iOS Cloud Environment |
| Tool **Memories** | An |

**Beispiel-Payload:**

```json
{
  "appName": "focus-flow",
  "idea": "Pomodoro-Timer mit Garten-Metapher, 3 Tabs",
  "figmaUrl": "https://figma.com/design/abc123/FocusFlow",
  "deploymentTarget": "iOS 16"
}
```

**Prompt:**

```
Neue iOS-App-Idee per Webhook.

App-Name: {appName}
Idee: {idea}
Figma: {figmaUrl}
Deployment: {deploymentTarget}

Führe den Orchestrator-Ablauf aus (AGENT-PROMPTS.md):
Product → Design → Architect → SwiftUI → QA.

Committe auf cursor/{appName}-77af. Warte auf grünes ios-build.yml.
```

---

## Variante B: Iteration-Bot (Scheduled oder Webhook)

| Einstellung | Wert |
|-------------|------|
| Trigger | Webhook (bei Feedback) oder Scheduled täglich |
| Memories | An |

**Prompt:**

```
Iteration-Bot: Lies FEEDBACK.md. Bearbeite alle Einträge mit Status „offen".

Design-Updates aus Figma-Links in design/figma-links.md berücksichtigen.
SwiftUI-Änderungen committen. QA: ios-build.yml grün. Security: Review aktualisieren wenn relevant.
Erledigte Einträge in FEEDBACK.md auf „erledigt" setzen.

Falls kein offenes Feedback: „Nichts zu tun" melden und beenden.
```

> **Empfehlung:** Webhook von Shortcut/Formular triggern, wenn du Feedback in `FEEDBACK.md` committed hast.

---

## Variante C: GitHub Issue → Agent

1. Issue mit Label `app-idea` anlegen (Template: `.github/ISSUE_TEMPLATE/app-idea.md`)
2. Automation auf Issue-Event (wenn verfügbar) oder manuell starten

**Prompt:**

```
Neues GitHub Issue mit Label app-idea.

Lies Issue-Body. Extrahiere App-Name, Idee, App-Typ, Figma-Link.
Führe Orchestrator-Ablauf aus. Referenziere Issue-Nummer in PR-Beschreibung.
```

---

## Memories vs. Git-Dateien

| Mechanismus | Vorteil |
|-------------|---------|
| **prd/, spec/, FEEDBACK.md** (Git) | Versioniert, diffbar, Quelle der Wahrheit |
| **design/figma-links.md** (Git) | Figma-Referenzen nachvollziehbar |
| **Memories** (Automation) | Schnelle Präferenzen („Nutzer bevorzugt iOS 18", „Deutsch UI") |

**Empfehlung:** Git-Dateien für harte Regeln, Memories für Nuancen.

---

## Figma-Workflow in Automation

Wenn Automation Figma-URLs erhält:

1. Agent lädt **figma-design-to-code** + **figma-swiftui** Skills
2. `get_design_context` mit `swift` / `swiftui`
3. Tokens in `tokens/` + DesignTokens in App
4. `design/figma-links.md` aktualisieren

Figma MCP muss in Cursor authentifiziert sein.

---

## Phase 5 (Ausblick)

- **Widgets / Live Activities** — eigener SubAgent + iOS 16.1+/18+
- **StoreKit Abo** — Product-SubAgent + Release-SubAgent
- **Mehrere Apps parallel** — je App ein `cursor/{app}-77af` Branch
