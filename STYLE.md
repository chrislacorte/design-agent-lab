# Stil-Profil

> Basis-Stil aus **Local Run 0** (2026-08-05). Wird bei jedem Agent-Lauf ergänzt, nicht überschrieben.

---

## Farben

| Rolle | Wert | Verwendung |
|-------|------|------------|
| Primär | `#f5a623` | Logo, CTA-Rahmen, Glow-Akzente |
| Primär dunkel | `#e8941a` | Hover, Gradient-Mitte |
| Primär tief | `#c73e1d` | Glow-Kern, Gradient-Ende |
| Sekundär | `#64748b` | Untertitel, Meta |
| Hintergrund | `#fdfbf4` | Seiten-Hintergrund (Warm Cream) |
| Surface | `#ffffff` | Karten, Panels |
| Text | `#1a1a1a` | Fließtext, Headlines |
| Text muted | `#4a4a4a` | Hilfstext |
| Border | `#e8e4da` | Trennlinien |
| Hintergrund dark | `#141414` | Glow-Grafiken auf dunklem Grund |

**Glow-Gradient:** Gelb (`#ffd54f`) → Orange-Gold (`#f5a623`) → Tief-Orange (`#e8941a`) → Rot-Kern (`#c73e1d`)

---

## Typografie

- **Basis:** Inter, system-ui Stack (`--font-family-base`)
- **Logo:** Regular + Bold Split — erster Teil regular, zweiter Teil bold (z. B. „Chris **Gerber**")
- **Hero H1:** `--font-size-hero` (clamp 2.25rem–3.75rem), `--font-weight-bold`, `--letter-spacing-tight`
- **Überschriften:** `--font-weight-semibold`, leichtes negatives Letter-Spacing
- **Fließtext:** 1rem / 1.5 Zeilenhöhe
- **Navigation:** `--font-size-base`, `--font-weight-regular`
- **Klein:** 0.9375rem für Meta und Labels

---

## Spacing

- Basis-Raster: **4px** (0.25rem)
- Layout-Padding: `clamp(1rem, 4vw, 2.5rem)`
- Max-Width: **1200px** (`--layout-max-width`)
- Karten-Padding: **1.5rem** (`--spacing-lg`)
- Sektions-Abstand: **2rem** (`--spacing-xl`)
- Border-Radius Karten: **12px** (`--radius-lg`)
- Pill-Buttons: **9999px** (`--radius-pill`)

---

## Komponenten

### Navbar
- Dreiteil-Layout: Brand links, Logo-Mark zentral, Links rechts
- Brand: Split-Gewicht (regular + bold)
- Nav-Links: gleichmäßiger Abstand, kein Unterstrich, Hover in Primärfarbe
- Hintergrund transparent auf Cream-Seiten

### Ghost Button (Pill)
- Hintergrund: transparent
- Border: 1.5px `--color-primary`
- Text: `--color-text`, `--font-weight-medium`
- Padding: `0.75rem 1.75rem`
- Radius: `--radius-pill`
- Hover: leichte Füllung `color-mix(in srgb, var(--color-primary) 12%, transparent)`

### Hero Text Block
- Linksbündig, großzügiger vertikaler Abstand
- H1 + Subtext + CTA als vertikale Gruppe
- Subtext: `--color-text-muted`, max-width ~36ch

### Organic Glow Graphic
- Organische Pinwheel-/Blütenformen mit Rotations-Symmetrie (4-, 6-, 8-Falt)
- Mehrschichtige SVG-Pfade mit `opacity` und `filter: blur()`
- Gradient-Füllung: `--gradient-glow-warm`
- Varianten: **cream** (soft auf hellem Grund), **dark** (leuchtend auf `#141414`), **accent** (Hero-Hintergrund)
- Optional: langsame Rotation-Animation (`20–30s linear infinite`)

### Hero Image
- Portrait zentral, unterer Rand mit linear-gradient fade in `--color-background`
- Dekoratives Glow-Element (Organic Graphic) dahinter, leicht versetzt
- Z-Index: Glow hinten, Portrait vorne

### Primary Button (Legacy Run 0)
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

---

## Do / Don't

**Do:** CSS-Variablen aus `tokens/design-tokens.css` nutzen.  
**Do:** Komponenten unter `showcase/components/YYYY-MM-DD-name/` isolieren.  
**Do:** Organic Glow als wiederverwendbares SVG-Muster mit CSS-Klassen für Varianten.  
**Do:** Warm Cream-Hintergrund für Portfolio-Layouts.  
**Don't:** Hardcoded Hex-Werte in Komponenten, wenn Token existiert.  
**Don't:** `STYLE.md` ohne neuen erkennbaren Stil-Muster erweitern.  
**Don't:** Kalte Blau-Töne als Primärfarbe — das widerspricht dem warmen Glow-System.

---

## Notizen

- Run 0: Demo-Willkommens-Karte ohne Referenz-Bild — Platzhalter-Stil (blau) für weitere Runs.
- Run 1 (2026-08-05): Stil aus Portfolio-Hero (Chris Gerber) + organische Glow-Grafiken extrahiert. Primärfarbe von Blau auf Orange-Gold umgestellt. Fünf Komponenten: Navbar, Ghost Button, Organic Glow, Hero Text, Landing Page.
