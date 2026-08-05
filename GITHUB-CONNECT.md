# GitHub verbinden — Schritt für Schritt

## Teil 1: GitHub CLI (Terminal) — für Push

1. Im Terminal sollte stehen: **One-time code** + Link `https://github.com/login/device`
2. Code im Browser eingeben und **Authorize** klicken
3. Prüfen:
   ```bash
   gh auth status
   ```

## Teil 2: Repo erstellen & pushen

Nach erfolgreichem Login:

```bash
cd /Users/designmachine/WebApps2026/design-agent-lab
gh repo create design-agent-lab --private --source=. --remote=origin --push
```

Falls Repo schon existiert:

```bash
git remote add origin https://github.com/thechrislacorte-ux/design-agent-lab.git
git push -u origin main
```

## Teil 3: Cursor mit GitHub verbinden (Cloud Agents)

Das ist **separat** von `gh` — nötig für Cloud Agents:

1. Öffne [cursor.com/dashboard/integrations](https://cursor.com/dashboard/integrations)
2. **GitHub** → Install / Connect
3. Zugriff auf **`design-agent-lab`** (oder „All repositories“) erlauben
4. Optional: On-Demand Usage + Spend Limit unter Billing aktivieren

## Teil 4: Cloud Environment

1. [cursor.com/dashboard/cloud-agents](https://cursor.com/dashboard/cloud-agents)
2. **New Environment** → Repo `design-agent-lab` wählen
3. **Agent-led setup** → Snapshot speichern

## Fertig?

- [ ] `gh auth status` zeigt eingeloggt
- [ ] Repo auf github.com/thechrislacorte-ux/design-agent-lab sichtbar
- [ ] Cursor Integrations → GitHub verbunden
- [ ] Cloud Environment angelegt

Dann: erster Cloud Run → [AGENT-PROMPTS.md](./AGENT-PROMPTS.md) Run 1
