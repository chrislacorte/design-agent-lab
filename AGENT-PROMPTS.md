# Cloud-Agent-Prompts (Copy & Paste)

Drei fertige Prompts für manuelle Testläufe. Platzhalter `{DATUM}` und `{NAME}` vor dem Start ersetzen (z. B. `2026-08-02`, `login`).

---

## Run 1 — Erstes Design, Stil anlegen

**Anhang:** 1 Design-Bild (Screenshot, Figma-Export, Foto …)

```
Lies zuerst STYLE.md und tokens/design-tokens.css (falls vorhanden).

Das angehängte Bild ist mein erster Stil-Referenz-Screen. Extrahiere daraus:
- Farben (Primär, Sekundär, Hintergrund, Text, Akzente)
- Typografie (Schriftarten, Größen, Gewichte)
- Spacing (Abstände, Padding, Radius)
- Sichtbare UI-Muster (Schatten, Borders, Buttons)

Aufgaben:
1. STYLE.md anlegen bzw. befüllen mit den extrahierten Regeln (Abschnitte: Farben, Typografie, Spacing, Komponenten, Do/Don't, Notizen)
2. tokens/design-tokens.css mit passenden CSS-Custom-Properties aktualisieren
3. Statische Login-Karte in HTML/CSS bauen unter showcase/components/{DATUM}-login/
4. Komponente in showcase/index.html verlinken (Galerie-Eintrag mit Datum und Name)
5. npm run dev starten, im Browser öffnen und Screenshot machen
6. Kurz bestätigen, ob die Umsetzung dem Input-Bild entspricht

Committe alle Änderungen auf dem aktuellen Branch.
```

---

## Run 2 — Zweites Design, Stil wiederverwenden

**Anhang:** 1 Design-Bild (anderer Screen, gleiche Marke/Marke-Familie)

```
Lies STYLE.md und tokens/design-tokens.css. Nutze den bestehenden Stil — erfinde Farben, Typo und Spacing nicht neu.

Das angehängte Bild ist ein zweiter Screen im gleichen Design-System. Baue einen Dashboard-Header (statisch, HTML/CSS) unter showcase/components/{DATUM}-dashboard-header/.

Regeln:
- Wiederverwende bestehende CSS-Variablen aus tokens/design-tokens.css
- Ergänze STYLE.md NUR wenn dieses Design neue, wiedererkennbare Muster liefert (z. B. neuer Button-Radius, Schatten-Stil, Navigations-Muster)
- Verlinke die Komponente in showcase/index.html
- npm run dev starten, Screenshot im Browser, Abgleich mit Input

Committe alle Änderungen.
```

---

## Run 3 — Nur Text, Kontext testen

**Kein Bild.** Optional: kurzer Verweis auf vorherige Komponente.

```
Lies STYLE.md, tokens/design-tokens.css und die bestehenden Komponenten in showcase/components/.

Baue eine einfache Primary-Button-Komponente (statisch, HTML/CSS) unter showcase/components/{DATUM}-{NAME}/.

Vorgaben (nur Text):
- Stil wie die Login-Karte aus Run 1 (gleiche Farben, Radius, Typo)
- Button-Hintergrund: grün statt der bisherigen Primärfarbe
- Hover-Zustand sichtbar machen
- Kurze Demo-Seite mit 2–3 Button-Varianten

Aktualisiere STYLE.md nur wenn du eine neue Button-Regel festhalten musst.
Verlinke in showcase/index.html, starte npm run dev, mache Screenshot.

Committe alle Änderungen.
```

---

## Standard-Prompt (für spätere Runs)

```
Lies STYLE.md und tokens/design-tokens.css. Implementiere mein neues Design in showcase/components/{DATUM}-{NAME}/. Aktualisiere STYLE.md nur mit neuen, wiedererkennbaren Mustern aus diesem Design. Verlinke die Komponente in showcase/index.html. Starte npm run dev, mache einen Screenshot im Browser und bestätige, dass es dem Input entspricht.
```
