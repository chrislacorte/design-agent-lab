# Stil-Profil

> Basis-Stil aus **Local Run 0** (2026-08-05). Wird bei jedem Agent-Lauf ergänzt, nicht überschrieben.

---

## Farben

| Rolle | Wert | Verwendung |
|-------|------|------------|
| Primär | `#2563eb` | Buttons, Links, Akzente |
| Sekundär | `#64748b` | Untertitel, Meta |
| Hintergrund | `#fafafa` | Seiten-Hintergrund |
| Surface | `#ffffff` | Karten, Panels |
| Text | `#1a1a1a` | Fließtext |
| Text muted | `#666666` | Hilfstext |
| Border | `#e5e5e5` | Trennlinien |

---

## Typografie

- **Basis:** system-ui Stack
- **Überschriften:** 600 (semibold), leichtes negatives Letter-Spacing
- **Fließtext:** 1rem / 1.5 Zeilenhöhe
- **Klein:** 0.9375rem für Meta und Labels

---

## Spacing

- Basis-Raster: **4px** (0.25rem)
- Karten-Padding: **1.5rem** (`--spacing-lg`)
- Sektions-Abstand: **2rem** (`--spacing-xl`)
- Border-Radius Karten: **12px** (`--radius-lg`)

---

## Komponenten

### Primary Button
- Hintergrund: `--color-primary`
- Text: weiß, `--font-weight-medium`
- Padding: `0.625rem 1.25rem`
- Radius: `--radius-md`
- Hover: leicht abdunkeln (`filter: brightness(0.95)`)

### Card
- Hintergrund: `--color-surface`
- Border: 1px `--color-border` oder `--shadow-md`
- Radius: `--radius-lg`
- Padding: `--spacing-lg`

### Media-Reihe (Scroll-Slide)
- Keine Vollbild-Bühne: Seite nutzt `--color-background`, Bilder als Reihe mit Abstand
- Drei Panels nebeneinander (max. ~18rem), Portrait `3 / 4`
- Sticky nur für die Galerie-Sektion, nicht als Fullscreen-Canvas
- UI-Chrome (Back-Link, Hinweis) über Tokens

---

## Do / Don't

**Do:** CSS-Variablen aus `tokens/design-tokens.css` nutzen.  
**Do:** Komponenten unter `showcase/components/YYYY-MM-DD-name/` isolieren.  
**Don't:** Hardcoded Hex-Werte in Komponenten, wenn Token existiert.  
**Don't:** `STYLE.md` ohne neuen erkennbaren Stil-Muster erweitern.

---

## Notizen

- Run 0: Demo-Willkommens-Karte ohne Referenz-Bild — Platzhalter-Stil für weitere Runs.
