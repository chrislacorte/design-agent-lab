# Feedback — Feinjustierung & Iteration

Trage hier deine Änderungswünsche ein. Der **Iteration-Bot** (und der Orchestrator) liest diese Datei zu Beginn jedes Runs.

## Format

```markdown
## YYYY-MM-DD — Kurztitel

**Status:** offen | in_arbeit | erledigt

**Priorität:** hoch | mittel | niedrig

**Änderungen:**
- Punkt 1
- Punkt 2

**Design-Referenz:** Figma-URL, Screenshot-Anhang oder „keine"
```

---

## Beispiel — Pilot bereit

**Status:** erledigt

**Änderungen:**
- iOS App Agent Lab Struktur angelegt
- Pilot-App QuickNoteIOS scaffolded

**Nächste Idee:** Trage hier deine App-Idee ein — z. B.:

```markdown
## 2026-08-19 — Meine Focus-App

**Status:** offen

**Priorität:** hoch

**Änderungen:**
- Neue App „FocusFlow" statt QuickNote erweitern
- Pomodoro-Timer mit Garten-Metapher
- Tab-Navigation: Timer, Statistik, Einstellungen

**Design-Referenz:** https://figma.com/design/... (Frame: Home)
```

Der Orchestrator startet dann: Product → Design → Architect → SwiftUI → QA.
