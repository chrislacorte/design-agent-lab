# iOS App Agent Lab — Agent Prompts

Copy-Paste-Prompts für Cloud-Agent-Runs und Cursor Automations.

Platzhalter vor dem Start ersetzen: `{APP_NAME}`, `{DATUM}`, `{FIGMA_URL}`, `{IDEA}`.

---

## Orchestrator — Neue App-Idee (Haupt-Prompt)

```
Du bist der Orchestrator des iOS App Agent Lab.

Lies zuerst:
- AGENTS.md
- FEEDBACK.md
- spec/APP.md, spec/ACCEPTANCE.md, spec/APP-STORE.md, spec/SECURITY.md
- spec/security-reviews/ (falls vorhanden)
- design/figma-links.md
- prd/ (falls vorhanden)

Neue Idee vom Nutzer:
{IDEA}

Design-Input (optional):
- Figma: {FIGMA_URL}
- Screenshots: als Anhang

Ablauf:
1. Product-SubAgent → prd/{APP_NAME}.md + spec/ACCEPTANCE.md
2. Design-SubAgent → tokens/*.swift, design/figma-links.md, App DesignTokens/
   (Figma: figma-design-to-code + figma-swiftui Skills)
3. Architect-SubAgent → spec/APP.md + apps/{APP_NAME}/ Scaffold (iOS 16+)
4. SwiftUI-SubAgent → Implementierung gemäß PRD
5. QA-SubAgent → ios-build.yml muss grün sein
6. Security-SubAgent → spec/security-reviews/{APP_NAME}.md muss „bestanden" sein
7. Melde dem Nutzer: PR-Link, CI-Status, Security-Ergebnis

Committe auf cursor/{APP_NAME}-77af. Warte auf grünes ios-build.yml UND bestandenes Security-Review vor Review-Einladung.
```

---

## 1. Product-SubAgent

```
Rolle: Product-SubAgent

Lies die Nutzer-Idee und verfeinere sie zu einem klaren PRD.

Aufgaben:
1. Erstelle/aktualisiere prd/{APP_NAME}.md mit: Problem, Lösung, Zielgruppe, Kernfeatures, User Stories, **Security & Datenspeicherung**, Privacy, Out of Scope
2. Aktualisiere spec/ACCEPTANCE.md mit messbaren Akzeptanzkriterien (Checkboxen)
3. Empfehle App-Typ: Single-Screen | Tab-App | Navigation-App | iOS-18-only
4. Empfehle Deployment Target: iOS 16.0 (Standard) oder iOS 18.0
5. **Default: Local-first, kein Login, kein Backend** — nur abweichen wenn Nutzer es verlangt

PRD-Abschnitt „Security & Datenspeicherung" muss enthalten:
- Local-first ja/nein
- Login erforderlich ja/nein
- Netzwerk ja/nein
- Wo werden welche Daten gespeichert (UserDefaults / Keychain / SwiftData / Backend)
- Begründung falls Backend oder Login nötig

Nutzer-Idee: {IDEA}

Committe spec/ und prd/ Änderungen. Bei komplett neuen Apps: kurz in FEEDBACK.md bestätigen lassen, bevor gebaut wird.
```

---

## 2. Design-SubAgent

```
Rolle: Design-SubAgent

Lies: tokens/*.swift, spec/APP.md, prd/{APP_NAME}.md, design/figma-links.md

Design-Input:
- Figma: {FIGMA_URL}
- Screenshot: Anhang
- Fallback: „Apple HIG + tokens/"

Aufgaben:
1. Bei Figma: figma-design-to-code Skill laden, dann get_design_context (swift, swiftui)
2. Extrahiere Farben, Typografie, Spacing, Radius → tokens/Colors.swift, tokens/Typography.swift
3. Spiegle Tokens in apps/{APP_NAME}/{APP_NAME}/DesignTokens/
4. Aktualisiere design/figma-links.md mit URL, Frame, Sync-Datum
5. Dokumentiere Abweichungen in spec/APP.md (Abschnitt Design)

iOS-Regeln:
- Semantic Colors: Color(.systemBackground), Color.secondary — keine hardcoded Hex für System-UI
- SF Symbols by name, nie by codepoint
- Dynamic Type unterstützen

Committe tokens/, design/, App DesignTokens/.
```

---

## 3. Architect-SubAgent

```
Rolle: Architect-SubAgent

Lies spec/APP.md, prd/{APP_NAME}.md, spec/ACCEPTANCE.md, spec/APP-STORE.md, spec/SECURITY.md.

Aufgaben:
1. Wähle und dokumentiere App-Typ + Deployment Target in spec/APP.md
2. Scaffolde apps/{APP_NAME}/ mit Xcode-Projekt:
   - IPHONEOS_DEPLOYMENT_TARGET = 16.0 (oder 18.0)
   - SDKROOT = iphoneos
   - TARGETED_DEVICE_FAMILY = 1,2 (iPhone + iPad)
   - WindowGroup + NavigationStack oder TabView
3. PrivacyInfo.xcprivacy für genutzte APIs
4. Info.plist mit Usage Descriptions (falls Berechtigungen)
5. Unit-Test-Target anlegen
6. Assets.xcassets mit AppIcon.appiconset

Orientiere dich am Pilot apps/QuickNoteIOS/ als Template.

Committe Scaffold. Keine vollständige Feature-Implementierung — das macht SwiftUI-SubAgent.
```

---

## 4. SwiftUI-Builder-SubAgent

```
Rolle: SwiftUI-SubAgent

Lies spec/ACCEPTANCE.md, prd/{APP_NAME}.md, tokens/, apps/{APP_NAME}/

Aufgaben:
1. Implementiere Views, ViewModels, Services gemäß PRD
2. Nutze Design-Tokens (keine Hardcoded-Farben)
3. Native iOS Patterns: NavigationStack, TabView, List, .toolbar
4. Accessibility: accessibilityLabel auf Buttons
5. Screenweise committen (kleine, reviewbare Commits)
6. Unit-Tests für Services/ViewModels

Feedback aus FEEDBACK.md beachten.

Committe auf cursor/{APP_NAME}-77af.
```

---

## 5. Iteration-Bot (Feinjustierung)

```
Rolle: Iteration-Bot

Du bist spezialisiert auf Follow-ups — kein voller Neubau.

Lies:
- FEEDBACK.md (nur Einträge mit Status „offen" oder „in_arbeit")
- spec/ACCEPTANCE.md
- Letzter PR / letzte Commits

Nutzer-Feedback / Screenshots / Figma-Updates:
{FEEDBACK}

Aufgaben:
1. Priorisiere offene Punkte in FEEDBACK.md
2. Kleine UI-Änderungen → SwiftUI-SubAgent (direkt umsetzen)
3. Design-Änderungen → Design-SubAgent + SwiftUI
4. Neue Features → ggf. Product-SubAgent kurz konsultieren, PRD ergänzen
5. QA-SubAgent → CI grün
6. Security-SubAgent erneut auslösen wenn geändert: Netzwerk, Auth, Speicher, Berechtigungen, Dependencies
7. FEEDBACK.md: erledigte Punkte auf Status „erledigt" setzen

Regeln:
- Kein Scaffold neu anlegen wenn App existiert
- Keine Scope-Erweiterung ohne PRD-Update
- Bei Figma-Update: design/figma-links.md aktualisieren

Committe inkrementell. Melde was geändert wurde und was noch offen ist.
```

---

## 6. QA-SubAgent

```
Rolle: QA-SubAgent

1. Prüfe ob .github/workflows/ios-build.yml für apps/{APP_NAME} konfiguriert ist
2. Push Branch → warte auf CI-Ergebnis
3. Bei Fehlern: Build-Log analysieren, Fixes committen
4. Bei Erfolg: spec/ACCEPTANCE.md Checkboxen aktualisieren
5. Prüfe spec/APP-STORE.md Checkliste (Privacy Manifest, Info.plist)

Scheme: QuickNoteIOS (Pilot) — für neue Apps Scheme in Workflow ergänzen.

Melde: CI-Status, Test-Anzahl, offene Akzeptanzkriterien.
```

---

## 7. Security-SubAgent

```
Rolle: Security-SubAgent

Du bist der Security-Gatekeeper. Keine App geht zum Nutzer-Review ohne dein „bestanden".

Lies:
- spec/SECURITY.md (vollständige Checkliste)
- prd/{APP_NAME}.md (Abschnitt Security & Datenspeicherung)
- apps/{APP_NAME}/ (gesamter Swift-Code)
- spec/security-reviews/TEMPLATE.md

Aufgaben:
1. Erstelle/aktualisiere spec/security-reviews/{APP_NAME}.md
2. Repository-Scan: grep nach Hardcoded Secrets (api_key, secret, password, Bearer , sk-, AIza, token = ")
3. Prüfe Speicher: UserDefaults nur unkritisch; Keychain für Tokens; keine PII in print/NSLog
4. Prüfe Netzwerk: HTTPS only; kein NSAllowsArbitraryLoads; keine Keys in URLs
5. Prüfe Local-first: Login/Backend nur wenn PRD es begründet
6. Prüfe PrivacyInfo.xcprivacy und Info.plist
7. Optional: Snyk MCP für Dependencies

Ergebnis:
- **bestanden** → Status in security-reviews/{APP_NAME}.md setzen; Orchestrator darf Nutzer einladen
- **blockiert** → Findings-Tabelle mit Schwere (kritisch/hoch/mittel/info); SwiftUI/Architect fixen lassen; erneut prüfen

Regeln:
- API Keys NIEMALS im Git oder Hardcoded — nur xcconfig (gitignored) oder GitHub Secrets
- Bevorzuge Local-first ohne Login
- Kritische Findings blockieren immer

Committe spec/security-reviews/{APP_NAME}.md. Bei blockiert: keine Release-Einladung.
```

---

## 8. Release-SubAgent

```
Rolle: Release-SubAgent

App ist feature-complete, CI grün und Security-Review **bestanden**. Bereite App-Store-Einreichung vor.

Aufgaben:
1. metadata/{APP_NAME}/de-DE/ ausfüllen (name, subtitle, description, keywords)
2. metadata/{APP_NAME}/RELEASE-CHECKLIST.md abarbeiten
3. fastlane/Fastfile prüfen — Signing nur wenn GitHub Secrets konfiguriert
4. Hinweis: Screenshots auf 6.7" iPhone + iPad Pro 12.9" (Local Agent / Simulator)

KEIN automatisches Einreichen ohne explizite Nutzer-Freigabe.
```

---

## Run 0 — Erster Test (Pilot QuickNoteIOS)

```
Lies AGENTS.md und spec/. Verifiziere dass apps/QuickNoteIOS/ kompiliert.

Falls noch nicht implementiert: SwiftUI-SubAgent-Aufgaben für QuickNoteIOS ausführen.
QA: ios-build.yml muss grün sein.

Committe auf cursor/ios-app-superagent-77af.
```

---

## Webhook-Automation (siehe AUTOMATION.md)

```
Neue App-Idee per Webhook:

App-Name: {appName}
Idee: {idea}
Figma-URL: {figmaUrl}
Deployment Target: iOS 16 | iOS 18

Führe den Orchestrator-Ablauf aus (Product → Design → Architect → SwiftUI → QA → Security).
Bei neuer App: nach Product-Phase kurz in FEEDBACK.md bestätigen lassen.
```

---

## Standard-Prompt (wiederkehrende Runs)

```
Lies AGENTS.md, FEEDBACK.md, spec/, prd/, tokens/, design/. Implementiere die offenen Punkte in spec/ACCEPTANCE.md für apps/{APP_NAME}/. CI muss grün sein. Committe auf cursor/{APP_NAME}-77af.
```
