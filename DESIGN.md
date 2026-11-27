---
version: alpha
name: Arc
description: |
  Arc's design system embodies a bold, forward-thinking identity centred on
  vibrant digital energy and precision. The aesthetic combines deep,
  high-contrast dark backgrounds with striking accents rendered in pure white
  and electric blue, creating a visual language that feels both modern and
  intensely focused. The typography employs a diverse font family stack—from
  expressive display typefaces like Exposure and Marlin to precise system
  fonts—reinforcing Arc's positioning as a technology product with personality.
  The system embraces negative space, deliberate colour blocking, and minimal
  ornamentation, allowing content and interaction to take centre stage.
  Gradients are subtle and decorative rather than structural, applied sparingly
  to section backgrounds. The overall mood is confident, accessible, and
  unapologetically bold—designed for users who demand clarity and visual
  sophistication from their tools.
source:
  url: "https://arc.net"
  pagesAnalyzed: 6
  extractedAt: 2026-11-03
  tokensMeasured: true
colors:
  primary: "#FFFFFF"
  accent: "#0047FF"
  canvas: "#0B0B0B"
  surface-alt: "#3139FB"
  on-primary: "#222222"
  ink: "#FFFFFF"
  body: "#FFFCEC"
  muted: "#9F9F9F"
  faint: "#7F7F7F"
  hairline: "#000000"
  accent-1: "#6E5DBF"
  accent-2: "#2702C2"
  accent-3: "#3C3C43"
  neutral-1: "#1A1A1A"
typography:
  display-xl:
    fontFamily: "Exposure VAR"
    fontSize: 76px
    fontWeight: 600
    lineHeight: 1.13
    letterSpacing: -2.43px
  display-lg:
    fontFamily: Marlin
    fontSize: 67px
    fontWeight: 700
    lineHeight: 1
    letterSpacing: -2.68px
  display-md:
    fontFamily: "Exposure VAR"
    fontSize: 64px
    fontWeight: 600
    lineHeight: 1.06
    letterSpacing: -1.92px
  display-sm:
    fontFamily: "Marlin Soft SQ"
    fontSize: 45.51px
    fontWeight: 700
    lineHeight: 0.93
    letterSpacing: -1.82px
  heading-xxl:
    fontFamily: "ABC Oracle"
    fontSize: 38px
    fontWeight: 350
    lineHeight: 1.29
    letterSpacing: -1.14px
  heading-xl:
    fontFamily: -apple-system
    fontSize: 36px
    fontWeight: 700
    letterSpacing: 0px
  heading-lg:
    fontFamily: -apple-system
    fontSize: 28px
    fontWeight: 600
    lineHeight: 1.29
    letterSpacing: 0px
  heading-md:
    fontFamily: -apple-system
    fontSize: 24px
    fontWeight: 600
    letterSpacing: 0px
  heading-sm:
    fontFamily: "ABC Oracle"
    fontSize: 20px
    fontWeight: 350
    lineHeight: 1.42
    letterSpacing: -0.4px
  heading-xs:
    fontFamily: "ABC Oracle"
    fontSize: 16px
    fontWeight: 350
    letterSpacing: 0px
  body-xl:
    fontFamily: "ABC Oracle"
    fontSize: 22px
    fontWeight: 350
    lineHeight: 1.41
    letterSpacing: -0.66px
  body-lg:
    fontFamily: "ABC Oracle"
    fontSize: 21px
    fontWeight: 350
    lineHeight: 1.42
    letterSpacing: -0.63px
  body-md:
    fontFamily: "ABC Oracle"
    fontSize: 20px
    fontWeight: 350
    lineHeight: 1.42
    letterSpacing: -0.6px
  body-sm:
    fontFamily: "ABC Oracle"
    fontSize: 17px
    fontWeight: 350
    lineHeight: 1.54
    letterSpacing: -0.25px
  body-sm-tight:
    fontFamily: "ABC Oracle"
    fontSize: 17px
    fontWeight: 350
    lineHeight: 1.41
    letterSpacing: -0.51px
  body-sm-strong:
    fontFamily: "ABC Oracle"
    fontSize: 17px
    fontWeight: 400
    lineHeight: 1.41
    letterSpacing: -0.51px
  nav:
    fontFamily: "Marlin Soft SQ"
    fontSize: 14px
    fontWeight: 500
    letterSpacing: -0.28px
  button-xl:
    fontFamily: "ABC Oracle"
    fontSize: 22px
    fontWeight: 350
    lineHeight: 1.2
    letterSpacing: -0.44px
  button-lg:
    fontFamily: -apple-system
    fontSize: 14px
    fontWeight: 600
    lineHeight: 2.07
    letterSpacing: -0.14px
  button-md:
    fontFamily: -apple-system
    fontSize: 13.3333px
    fontWeight: 500
    letterSpacing: 0px
  button-sm:
    fontFamily: -apple-system
    fontSize: 12px
    fontWeight: 500
    letterSpacing: 0px
  label:
    fontFamily: -apple-system
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.5
    letterSpacing: 0px
  caption-sm:
    fontFamily: InterVariable
    fontSize: 12px
    fontWeight: 600
    letterSpacing: 0.4px
  caption-xs:
    fontFamily: -apple-system
    fontSize: 11px
    fontWeight: 500
    lineHeight: 1
    letterSpacing: -0.44px
  code-md:
    fontFamily: "ABC Favorit Mono"
    fontSize: 16px
    fontWeight: 400
    letterSpacing: 0px
    textTransform: uppercase
  code-md-strong:
    fontFamily: "ABC Favorit Mono"
    fontSize: 16px
    fontWeight: 700
    letterSpacing: 0px
    textTransform: uppercase
  code-sm:
    fontFamily: "ABC Favorit Mono"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: 1.82px
    textTransform: uppercase
  code-sm-tight:
    fontFamily: "ABC Favorit Mono"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.06
    letterSpacing: 1.82px
    textTransform: uppercase
  code-xs:
    fontFamily: "ABC Favorit Mono"
    fontSize: 12px
    fontWeight: 700
    letterSpacing: 0.4px
    textTransform: uppercase
rounded:
  none: 0px
  xs: 10px
  sm: 12px
  full: 9999px
spacing:
  xxs: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 20px
  xl: 24px
  xxl: 32px
  xxxl: 36px
  section: 40px
  band: 48px
borderWidths:
  thin: 1px
shadows:
  sm: "rgba(0, 0, 0, 0.1) 0px 5px 5px 0px"
elevationStrategy: single-tier
themes:
  derived: light   # the other theme is the site's measured palette
  light:
    bg: "#F7F9FF"
    surface: "#EDEFF5"
    surfaceRaised: "#E6E8ED"
    text: "#10141D"
    textMuted: "#676A71"
    border: "#D4D6DB"
    accent: "#0047FF"
    accentFg: "#FFFFFF"
    focusRing: "#0047FF"
    elevation: shadow
  dark:
    bg: "#0B0B0B"
    surface: "#3139FB"
    surfaceRaised: "#4149FB"
    text: "#FFFFFF"
    textMuted: "#FFFCEC"
    border: "#000000"
    accent: "#0047FF"
    accentFg: "#FFFFFF"
    focusRing: "#0047FF"
    elevation: "border+surface"
gradients:
  - context: section
    kind: linear
    value: "linear-gradient(rgba(245, 245, 245, 0.84), rgba(245, 245, 245, 0.84)), linear-gradient(rgb(255, 255, 255) 80px, rgba(255, 255, 255, 0) 200px)"
  - context: section
    kind: linear
    value: "linear-gradient(color(srgb 0.552941 0.482353 1 / 0.16), color(srgb 0.552941 0.482353 1 / 0.16)), linear-gradient(rgba(0, 0, 0, 0), rgba(0, 0, 0, 0)), none"
  - context: section
    kind: linear
    value: "linear-gradient(color(srgb 1 0.666667 0.2 / 0.16), color(srgb 1 0.666667 0.2 / 0.16)), linear-gradient(rgba(0, 0, 0, 0), rgba(0, 0, 0, 0)), none"
  - context: section
    kind: linear
    value: "linear-gradient(color(srgb 0.0352941 0.788235 0.988235 / 0.16), color(srgb 0.0352941 0.788235 0.988235 / 0.16)), linear-gradient(rgba(43, 127, 174, 0.12), rgba(43, 127, 174, 0.12)), none"
  - context: section
    kind: linear
    value: "linear-gradient(color(srgb 0.113725 0.933333 0.717647 / 0.16), color(srgb 0.113725 0.933333 0.717647 / 0.16)), linear-gradient(rgba(43, 127, 174, 0.12), rgba(43, 127, 174, 0.12)), none"
  - context: section
    kind: linear
    value: "linear-gradient(90deg, rgb(214, 214, 214) 0%, rgb(222, 222, 222) 26.93%, rgb(222, 222, 222) 74.77%, rgb(214, 214, 214) 100%)"
components:
  button-primary:
    backgroundColor: "rgba(255, 255, 255, 0.12)"
    textColor: "{colors.ink}"
    fontSize: 16px
    fontWeight: 400
    fontFamily: "ABC Oracle"
    padding: "14px 24px 16px 24px"
    rounded: 60px
    height: 50.4688px
    lineHeight: 1.28
  button-outline:
    typography: "{typography.button-lg}"
    backgroundColor: "{colors.primary}"
    textColor: "{colors.hairline}"
    padding: "8px 16px 8px 16px"
    rounded: "{rounded.xs}"
    border: "1px solid rgba(0, 0, 0, 0.2)"
    height: 47px
  button-text:
    typography: "{typography.button-lg}"
    backgroundColor: "{colors.primary}"
    textColor: "{colors.accent-2}"
    padding: "8px 0px 8px 0px"
    rounded: "{rounded.xs}"
    boxShadow: "rgba(0, 0, 0, 0.1) 0px 5px 5px 0px"
    height: 45px
  card:
    typography: "{typography.heading-sm}"
    textColor: "{colors.ink}"
    padding: "0px 412.5px 180px 412.5px"
  card-sm:
    typography: "{typography.heading-xs}"
    textColor: "{colors.hairline}"
    padding: "13px 0px 18px 27px"
  badge-filled:
    backgroundColor: "{colors.neutral-1}"
    textColor: "{colors.ink}"
    fontSize: 13px
    fontWeight: 350
    fontFamily: "ABC Oracle"
    padding: "0px 10px 0px 10px"
    rounded: 999px
    height: 24px
    lineHeight: 1.85
  badge-text:
    textColor: "{colors.ink}"
    fontSize: 13px
    fontWeight: 350
    fontFamily: "ABC Oracle"
    height: 24px
    lineHeight: 1.85
  footer:
    typography: "{typography.heading-sm}"
    textColor: "{colors.ink}"
  footer-sm:
    backgroundColor: "{colors.surface-alt}"
    textColor: "{colors.body}"
    fontSize: 16px
    fontWeight: 400
    fontFamily: Marlin
  link:
    textColor: "color(srgb 0 0 0 / 0.4)"
    fontSize: 17px
    fontWeight: 350
    fontFamily: "ABC Oracle"
    padding: "0px 24px 0px 24px"
    rounded: "{rounded.sm}"
    lineHeight: 1
  link-2:
    textColor: "{colors.hairline}"
    fontSize: 18px
    fontWeight: 350
    fontFamily: "ABC Oracle"
    padding: "0px 24px 0px 24px"
    rounded: "{rounded.sm}"
    boxShadow: "{colors.hairline} 0px 0px 0px 1px"
    lineHeight: 1
  navigation:
    textColor: "{colors.hairline}"
    fontSize: 16px
    fontWeight: 400
    fontFamily: Marlin
    height: 36px
states:
  button-focus-visible:
    target: button
    state: focus-visible
    boxShadow: none
  other-hover:
    target: other
    state: hover
    backgroundColor: "rgba(255, 255, 255, 0.2)"
  other-focus-visible:
    target: other
    state: focus-visible
    outline: "{colors.primary} solid 2px"
    outlineColor: "{colors.ink}"
    outlineWidth: 2px
  other-focus:
    target: other
    state: focus
    outline: none
  button-hover:
    target: button
    state: hover
    backgroundColor: "rgb(226, 226, 226)"
  button-disabled:
    target: button
    state: disabled
    opacity: 0.4
  link-hover:
    target: link
    state: hover
    textDecoration: underline
  other-active:
    target: other
    state: active
    transform: "scale(0.98)"
breakpoints:
  - width: 375
    containerWidth: 351
    gridColumns: 2
    navLinksVisible: 0
    menuToggleVisible: true
    headingPx: 52
    bodyPx: 16
    sectionPaddingX: 24
  - width: 768
    containerWidth: 645
    gridColumns: 2
    navLinksVisible: 0
    menuToggleVisible: true
    headingPx: 72
    bodyPx: 16
    sectionPaddingX: 61
  - width: 1024
    containerWidth: 860
    gridColumns: 2
    navLinksVisible: 0
    menuToggleVisible: true
    headingPx: 76
    bodyPx: 16
    sectionPaddingX: 82
  - width: 1280
    containerWidth: 950
    gridColumns: 3
    navLinksVisible: 0
    menuToggleVisible: true
    headingPx: 76
    bodyPx: 16
    sectionPaddingX: 165
  - width: 1440
    containerWidth: 1069
    gridColumns: 3
    navLinksVisible: 0
    menuToggleVisible: true
    headingPx: 76
    bodyPx: 16
    sectionPaddingX: 185
coverage:
  stylesheetsBlocked: false
  responsiveMeasured: true
  archetypesDetected: 0
  archetypesUnnamed: 0
  statesFound: 35
  gradientsFound: 7
  semanticRampDeclared: false
  rolesUnassigned: 4
---

# Design System Inspired by Arc

## 1. Visual Theme & Atmosphere

Arc's design system embodies a bold, forward-thinking identity centred on vibrant digital energy and precision. The aesthetic combines deep, high-contrast dark backgrounds with striking accents rendered in pure white and electric blue, creating a visual language that feels both modern and intensely focused. The typography employs a diverse font family stack—from expressive display typefaces like Exposure and Marlin to precise system fonts—reinforcing Arc's positioning as a technology product with personality. The system embraces negative space, deliberate colour blocking, and minimal ornamentation, allowing content and interaction to take centre stage. Gradients are subtle and decorative rather than structural, applied sparingly to section backgrounds. The overall mood is confident, accessible, and unapologetically bold—designed for users who demand clarity and visual sophistication from their tools.

**Key Characteristics**
- Ultra-high contrast (pure white and deep black backgrounds)
- Electric brand accent (`{colors.accent}` — `#0047FF`) paired with achromatic primary (`{colors.primary}` — `#FFFFFF`)
- Precision typography with tight negative tracking on display sizes
- Colour-blocking depth strategy; minimal use of shadows
- Pill-shaped button and badge radii contrasted against sharp-edged cards
- Supportive gradient overlays on hero sections
- Deliberate opacity and transform-based micro-interactions
- System-first font pairing (ABC Oracle for body, -apple-system for UI, display faces for hero)

## 2. Color Palette & Roles

### Primary
- **Primary / Brand / Ink** (`{colors.primary}` — `#FFFFFF`): Primary text colour, brand accent, active states, and primary CTA fills. The achromatic counterpart to the electric blue accent.
- **Brand Accent** (`{colors.accent}` — `#0047FF`): Core brand hue; used for section band backgrounds, interactive accents, and secondary visual hierarchy. Electric and saturated.

### Accent Colors
- **Accent / Decorative** (`{colors.accent-1}` — `#6E5DBF`): No measured role; reserved for future or decorative use (e.g. gradients, illustrations).
- **Accent / Decorative** (`{colors.accent-2}` — `#2702C2`): No measured role; decorative only.
- **Accent / Decorative** (`{colors.accent-3}` — `#3C3C43`): No measured role; decorative only.

### Neutral Scale
- **Canvas** (`{colors.canvas}` — `#0B0B0B`): Default page background; near-black, almost pure.
- **On Primary** (`{colors.on-primary}` — `#222222`): Text and labels rendered on brand surfaces; dark grey.
- **Neutral** (`{colors.neutral-1}` — `#1A1A1A`): Secondary surface or mid-tone neutral.
- **Surface Alt** (`{colors.surface-alt}` — `#3139FB`): Alternating section band background; vibrant blue (distinct from the brand accent; used for hero and feature sections).
- **Body** (`{colors.body}` — `#FFFCEC`): Body copy on light/neutral backgrounds; warm off-white.
- **Muted** (`{colors.muted}` — `#9F9F9F`): Secondary text, captions, de-emphasized content.
- **Faint** (`{colors.faint}` — `#7F7F7F`): Tertiary text, placeholders, minimal emphasis.

### Surface & Borders
- **Hairline** (`{colors.hairline}` — `#000000`): 1px borders, dividers, and finest structural lines.

## 3. Typography Rules

### Font Family

**Primary (Display & Headlines)**
ABC Oracle, Exposure VAR, Marlin, Marlin Soft SQ — serif and sans-serif display faces for visual impact and brand recognition.

**Secondary (Body & UI)**
-apple-system, InterVariable — system fonts for accessibility and legibility at small sizes.

**Monospace**
ABC Favorit Mono — uppercase, spaced monospace for code and technical labels.

**Fallback Stack**
-apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif

### Hierarchy

| Role | Font | Size | Weight | Line Height | Letter Spacing | Notes |
|---|---|---|---|---|---|---|
| display-xl | Exposure VAR | 76px | 600 | 1.13 | -2.43px | Maximum hero impact; ultra-tight tracking |
| display-lg | Marlin | 67px | 700 | 1.00 | -2.68px | Monumental headlines; extreme negative tracking |
| display-md | Exposure VAR | 64px | 600 | 1.06 | -1.92px | Large hero headlines |
| display-sm | Marlin Soft SQ | 45.51px | 700 | 0.93 | -1.82px | Feature section headings |
| heading-xxl | ABC Oracle | 38px | 350 | 1.29 | -1.14px | Major section breaks |
| heading-xl | -apple-system | 36px | 700 | — | 0px | Upper heading tier; system weight |
| heading-lg | -apple-system | 28px | 600 | 1.29 | 0px | Large subsection title |
| heading-md | -apple-system | 24px | 600 | — | 0px | Standard section heading |
| heading-sm | ABC Oracle | 20px | 350 | 1.42 | -0.40px | Subsection heading |
| heading-xs | ABC Oracle | 16px | 350 | — | 0px | Small label heading |
| body-xl | ABC Oracle | 22px | 350 | 1.41 | -0.66px | Large body text; generous line space |
| body-lg | ABC Oracle | 21px | 350 | 1.42 | -0.63px | Extended body; slightly compressed tracking |
| body-md | ABC Oracle | 20px | 350 | 1.42 | -0.60px | Primary body text |
| body-sm | ABC Oracle | 17px | 350 | 1.54 | -0.25px | Standard body; readable at all sizes |
| body-sm-tight | ABC Oracle | 17px | 350 | 1.41 | -0.51px | Compact body; tighter line space |
| body-sm-strong | ABC Oracle | 17px | 400 | 1.41 | -0.51px | Emphasized body text; weight 400 |
| button-xl | ABC Oracle | 22px | 350 | 1.20 | -0.44px | Large button label; full brand feel |
| button-lg | -apple-system | 14px | 600 | 2.07 | -0.14px | Primary UI button; system weight |
| button-md | -apple-system | 13.33px | 500 | — | 0px | Medium button; compact |
| button-sm | -apple-system | 12px | 500 | — | 0px | Small button; minimal |
| label | -apple-system | 14px | 500 | 1.50 | 0px | Table headers, form labels |
| nav | Marlin Soft SQ | 14px | 500 | — | -0.28px | Navigation link text |
| caption-xs | -apple-system | 11px | 500 | 1.00 | -0.44px | Tiny captions; tightly spaced |
| caption-sm | InterVariable | 12px | 600 | — | 0.40px | Small caption; widely spaced |
| code-xs | ABC Favorit Mono | 12px | 700 | — | 0.40px | Smallest code label |
| code-sm | ABC Favorit Mono | 13px | 400 | 1.43 | 1.82px | Code snippet; uppercase; wide spacing |
| code-sm-tight | ABC Favorit Mono | 13px | 400 | 1.06 | 1.82px | Compact code; uppercase |
| code-md | ABC Favorit Mono | 16px | 400 | — | 0px | Medium code block |
| code-md-strong | ABC Favorit Mono | 16px | 700 | — | 0px | Bold code block |

### Principles
- **Negative tracking on display:** Display and heading sizes employ tight letter-spacing (-2.43px to -0.40px) to create density and visual punch; never flatten this characteristic.
- **System fonts for interaction:** Buttons and navigation use -apple-system at weights 500–700 for clarity and platform alignment.
- **Brand fonts for content:** ABC Oracle and decorative faces (Exposure, Marlin) anchor body and hero copy, establishing personality.
- **Monospace with personality:** ABC Favorit Mono is uppercase and widely spaced, emphasizing technical precision without feeling cold.
- **Line-height scales with size:** Larger text uses compressed line-height (1.00–1.06); body text opens up (1.41–1.54) for readability.

## 4. Component Stylings

### Buttons

**Primary (Brand Accent)**
- Background: `rgba(255, 255, 255, 0.12)` (white with 12% opacity on dark background)
- Text Color: `rgb(255, 255, 255)` (`{colors.primary}`)
- Font: ABC Oracle, 16px, weight 400
- Padding: 14px 24px 16px 24px
- Border Radius: `{rounded.sm}` (12px)
- Border: none
- Line Height: 1.28 (20.48px measured)
- Height: 50px (measured)
- Width: 128px (measured, varies by content)
- Hover: Background becomes `rgba(255, 255, 255, 0.24)` (increased opacity); consider transform: none (flat interaction)
- Focus-Visible: Outline 2px solid `var(--accent)` (`{colors.accent}` — `#0047FF`)
- Disabled: Opacity 0.40
- Active: No explicit state provided; treat as hover

**Secondary / Outline**
- Background: `rgb(255, 255, 255)` (`{colors.primary}`)
- Text Color: `rgb(0, 0, 0)` (dark text on light background)
- Font: -apple-system, 14px, weight 600
- Padding: 8px 16px 8px 16px
- Border Radius: `{rounded.xs}` (10px)
- Border: 1px solid `rgba(0, 0, 0, 0.2)` (hairline with transparency)
- Line Height: 2.07 (29px measured)
- Height: 47px (measured)
- Width: 184px (measured, varies by content)
- Hover: Background `rgb(226, 226, 226)` (light grey); box-shadow: `rgba(0, 0, 0, 0.06) 0px 0px 0px 0.5px, rgba(0, 0, 0, 0.04) 0px 2px 4px, rgba(0, 0, 0, 0.09) 0px 14px 36px`
- Focus-Visible: Outline 2px solid `var(--accent)`
- Disabled: Opacity 0.40

**Ghost / Text**
- Background: transparent (`rgb(255, 255, 255)` on context, often overlay)
- Text Color: `rgb(39, 2, 194)` (derived from `{colors.accent-2}` — `#2702C2`)
- Font: -apple-system, 14px, weight 600
- Padding: 8px 0px 8px 0px (no horizontal padding; text-only)
- Border Radius: `{rounded.xs}` (10px)
- Border: none
- Box Shadow: `rgba(0, 0, 0, 0.1) 0px 5px 5px 0px`
- Line Height: 2.07 (29px measured)
- Height: 45px (measured)
- Width: 273px (measured, varies by content)
- Hover: Text-decoration underline; opacity 0.50
- Focus-Visible: Outline 2px solid `var(--accent)`
- Disabled: Opacity 0.40

### Cards & Containers

**Default Card (Hero / Full-Width)**
- Background: transparent (`rgba(0, 0, 0, 0)`)
- Text Color: `rgb(255, 255, 255)` (`{colors.primary}`)
- Font: ABC Oracle, 20px, weight 350
- Padding: 0px 412.5px 180px 412.5px (large asymmetric padding; content-centred)
- Border Radius: `{rounded.none}` (0px; sharp edges)
- Border: none
- Box Shadow: none (flat, no elevation)
- Line Height: 1.42 (28.4px measured)
- Height: varies (1864px measured on hero)
- Typically paired with background gradient or solid colour band

**Card (Compact / Secondary)**
- Background: `rgba(0, 0, 0, 0)` (transparent)
- Text Color: `rgb(0, 0, 0)` (dark text on light background)
- Font: ABC Oracle, 16px, weight 350
- Padding: 13px 0px 18px 27px (asymmetric; inset left padding)
- Border Radius: `{rounded.none}` (0px)
- Border: none
- Box Shadow: none (flat)
- Line Height: normal
- Height: varies (146px measured)
- Width: varies (517px measured)

### Badges

**Filled**
- Background: `rgb(26, 26, 26)` (`{colors.neutral-1}`)
- Text Color: `rgb(255, 255, 255)` (`{colors.primary}`)
- Font: ABC Oracle, 13px, weight 350
- Padding: 0px 10px 0px 10px
- Border Radius: `{rounded.full}` (9999px; pill shape)
- Border: none
- Line Height: 1.00 (24px measured; centre-aligned)
- Height: 24px
- Width: ~64px (varies by content)

**Text (Unfilled)**
- Background: transparent (`rgba(0, 0, 0, 0)`)
- Text Color: `rgb(255, 255, 255)` (`{colors.primary}`)
- Font: ABC Oracle, 13px, weight 350
- Padding: 0px 0px 0px 0px (no padding)
- Border Radius: `{rounded.none}` (0px; no visual container)
- Border: none
- Line Height: 1.00 (24px measured)
- Height: 24px
- Width: ~44px (varies by content)

**Hover / Focus:** No explicit interaction state provided; assume flat (no transform, no shadow).

### Navigation

**Nav Link**
- Background: transparent
- Text Color: `rgb(0, 0, 0)` (dark on light header, or `rgb(255, 255, 255)` on dark)
- Font: Marlin Soft SQ, 14px, weight 500
- Padding: 0px 0px 0px 0px (no padding; flow with container)
- Border Radius: `{rounded.none}` (0px)
- Border: none
- Line Height: normal
- Hover: Text-decoration underline
- Focus-Visible: Outline 2px solid `var(--accent)` (for accessibility)

**Navigation Container**
- Background: transparent
- Font: Marlin Soft SQ, 14px, weight 500
- Layout: Horizontal flex; gap and spacing per section `{spacing.md}` to `{spacing.lg}`
- Sticky Variant: z-index 100 (sticky header)
- Responsive Collapse: Mobile menu toggle appears at breakpoints ≤ 768px

### Links (Text-Based)

**Inline Link**
- Background: transparent
- Text Color: `color(srgb 0 0 0 / 0.4)` (dark grey, reduced opacity)
- Font: ABC Oracle, 17px, weight 350
- Padding: 0px 24px 0px 24px (horizontal inset)
- Border Radius: `{rounded.sm}` (12px; subtle container if needed)
- Border: none
- Line Height: 1.00 (17px measured)
- Hover: Text-decoration underline; opacity 0.50
- Focus-Visible: Outline 2px solid `var(--accent)`

**Link with Border**
- Background: transparent
- Text Color: `rgb(0, 0, 0)` (dark)
- Font: ABC Oracle, 18px, weight 350
- Padding: 0px 24px 0px 24px
- Border Radius: `{rounded.sm}` (12px)
- Border: 1px solid `rgb(0, 0, 0)` (hairline; full colour)
- Box Shadow: `rgb(0, 0, 0) 0px 0px 0px 1px` (outline effect)
- Line Height: 1.00 (18px measured)
- Hover: Transform scale(1.02); box-shadow elevated
- Focus-Visible: Outline 2px solid `var(--accent)`

## 5. Layout Principles

### Spacing System

Base unit: `{spacing.xs}` = 8px

**Full Scale:**
- `{spacing.xxs}` = 4px (hairline gaps, icon spacing)
- `{spacing.xs}` = 8px (tight component spacing)
- `{spacing.sm}` = 12px (compact padding)
- `{spacing.md}` = 16px (standard padding, gaps)
- `{spacing.lg}` = 20px (comfortable whitespace)
- `{spacing.xl}` = 24px (generous inset)
- `{spacing.xxl}` = 32px (section margins)
- `{spacing.xxxl}` = 36px (large section breaks)
- `{spacing.section}` = 40px (major section padding)
- `{spacing.band}` = 48px (hero band padding)

**Usage Context:**
- Component padding: `{spacing.sm}` to `{spacing.lg}`
- Section padding (vertical): `{spacing.section}` to `{spacing.band}`
- Section padding (horizontal): `{spacing.lg}` to `{spacing.xxxl}` (scales with viewport)
- Gap between elements: `{spacing.md}` to `{spacing.lg}`
- Hero / band internal padding: `{spacing.band}` (48px or more)

### Grid & Container

- **Max Content Width:** 1069px (at 1440px viewport, measured)
- **Grid Columns:** Responsive:
  - 375px: 2 columns
  - 768px: 2 columns
  - 1024px: 2 columns (measured layout shift)
  - 1280px and above: 3 columns
- **Column Gutter:** Varies; typically `{spacing.lg}` to `{spacing.xl}`
- **Section Padding-X (Horizontal Inset):**
  - 375px: `{spacing.xl}` (24px)
  - 768px: 61px (derived; ~3.75× base)
  - 1024px: 82px (derived; ~5× base)
  - 1280px: 165px (derived; ~10× base)
  - 1440px: 185px (derived; ~11.5× base)
- **Content Column Width:** Scales from 351px (375px viewport) to 1069px (1440px viewport)

### Whitespace Philosophy

Whitespace is intentional and scales with viewport. Small screens use tight but consistent insets (24px); larger screens employ expansive padding (165–185px) to centre content and create breathing room. Vertical rhythm is maintained via section bands with consistent background colours; hero sections use `{colors.surface-alt}` or gradient fills to define whitespace visually. No gutters collapse to 0; minimum spacing is always `{spacing.sm}` (12px).

### Border Radius Scale

- `{rounded.none}` = 0px — sharp, architectural edges; cards, containers, images
- `{rounded.xs}` = 10px — subtle roundness; links, secondary buttons, form fields
- `{rounded.sm}` = 12px — standard roundness; primary buttons, input focus states
- `{rounded.full}` = 9999px — maximum roundness; badges, avatar containers, pill buttons

**By Component:**
- Buttons (primary/secondary): `{rounded.sm}` (12px)
- Badges: `{rounded.full}` (9999px)
- Cards/Containers: `{rounded.none}` (0px)
- Images: `{rounded.none}` (0px)
- Form inputs: `{rounded.xs}` (10px, if styled)

### Border Widths

- **Thin** = 1px — hairline borders, dividers, button outlines (buttons, links)
- **No other widths measured** — this is a single-stroke system

## 6. Depth & Elevation

| Level | Treatment | Use |
|---|---|---|
| Flat (Base) | No shadow; flat colour fill or transparent | Cards, containers, badges, text |
| Soft (Minimal) | `rgba(0, 0, 0, 0.1) 0px 5px 5px 0px` (`{shadows.sm}`) | Secondary buttons, ghost interactions, subtle lift |
| Interactive (Hover) | `rgba(0, 0, 0, 0.06) 0px 0px 0px 0.5px, rgba(0, 0, 0, 0.04) 0px 2px 4px, rgba(0, 0, 0, 0.09) 0px 14px 36px` | Button hover states; elevated on interaction |
| Focused (Outline only) | `2px solid var(--accent)` (outline, not shadow) | Focus-visible states; no elevation, semantic only |

**Elevation Philosophy:**
Arc employs a **colour-blocking** strategy rather than shadow-heavy depth. The visual hierarchy is established through background colour shifts (e.g. `{colors.surface-alt}` — `#3139FB` for hero bands, `{colors.canvas}` — `#0B0B0B` for pages) and text colour contrast. Shadows are minimal, used sparingly only on hover/interactive states to signal affordance, not to create apparent depth. The system is fundamentally **flat with micro-interactions**—transform and opacity changes signal activity, while shadows remain restrained.

### Opacity Levels

- **0.60** (60%) — Medium transparency; semi-visible overlays, secondary elements
- **0.40** (40%) — Reduced visibility; disabled button fill, muted backgrounds
- **0.30** (30%) — Low visibility; subtle dividers, faint text
- **0.20** (20%) — Hairline transparency; borders, finest accents (e.g. `rgba(0, 0, 0, 0.2)`)
- **0.12** (12%) — Minimal fill; primary button background on dark (e.g. `rgba(255, 255, 255, 0.12)`)
- **0.11** (11%) — Near-invisible; subtle background tints
- **0.06** (6%) — Nearly imperceptible; finest hover state backgrounds

### Z-index / Layering

- **base** = 1, 3 — Default stacking context for static content
- **dropdown** = 50, 98, 99 — Menus, popovers, floating panels (layered; 50 < 98 < 99)
- **sticky** = 100 — Sticky headers, persistent navigation (above dropdowns)
- **modal** — Not measured; assume z-index ≥ 100 if implemented

## 7. Do's and Don'ts

### Do

- **Use colour-blocking for hierarchy.** Alternate section backgrounds between `{colors.canvas}` and `{colors.surface-alt}` to define zones; shadow is secondary to colour.
- **Apply tight letter-spacing to display text.** Negative tracking (-2.68px to -0.40px) is a brand signature; preserve it on all headline sizes.
- **Pair ABC Oracle with system fonts.** Use ABC Oracle for brand-forward copy; -apple-system for UI controls to ensure legibility and platform alignment.
- **Centre content on large screens.** Expand section padding-x to 165–185px at 1280px+ to create visual breathing room without changing grid structure.
- **Use pill-shaped badges (`{rounded.full}`) and sharp cards (`{rounded.none}`).** This contrast is intentional and defines the visual language.
- **Emphasize focus states with `2px solid var(--accent)` outlines.** Do not rely on shadow for focus; outline colour is Arc's affordance signal.
- **Scale opacity on hover, not shadow alone.** Buttons fade slightly or shift background opacity; reserve shadows for secondary states.
- **Respect grid column counts per breakpoint.** Mobile (375px–768px) is 2 columns; desktop (1024px+) is 2–3 columns. Do not force more columns on small screens.
- **Apply section padding asymmetrically if needed.** Horizontal inset can vary (e.g. 24px on mobile, 185px on desktop) to centre content without a hard max-width.

### Don't

- **Don't flatten display text tracking to 0px.** Negative letter-spacing is not a bug; it's intentional and creates Arc's visual density.
- **Don't add multiple shadow layers on components.** The system uses at most one shadow (`{shadows.sm}`) for elevation; stacked shadows feel over-designed and muddy the hierarchy.
- **Don't apply `{rounded.full}` to containers or cards.** Pill shapes are reserved for badges and micro-elements; cards and containers are sharp (`{rounded.none}`).
- **Don't mix serif and sans-serif in the same text hierarchy level.** ABC Oracle is the brand serif; -apple-system is the neutral sans. Keep them in their designated roles.
- **Don't use colour alone to convey meaning on interactive states.** Always pair colour changes with outline (on focus) or transform (on hover) so keyboard users get clear affordance signals.
- **Don't collapse vertical section spacing on small screens.** `{spacing.section}` (40px) remains even on 375px viewports; increase section padding-x instead to manage horizontal flow.
- **Don't invent semantic colours (error/success/warning).** The extracted system does not declare a semantic ramp; use the existing colour palette or note the absence in documentation.
- **Don't use opacity alone to disable buttons.** Pair opacity 0.40 with pointer-events: none or cursor: not-allowed to prevent interaction.
- **Don't exceed z-index 100 for sticky elements unless a true modal overlay is needed.** Sticky nav is z-index 100; dropdowns stay at 50–99 beneath it.

## 8. Responsive Behavior

### Breakpoints

| Viewport (Name) | Width | Content Column | Grid Columns | Largest Heading | Body Font Size | Section Padding-X | Key Changes |
|---|---|---|---|---|---|---|---|
| Mobile | 375px | 351px | 2 | 52px | 16px | 24px | Compact header; full-width nav toggle visible; hero text scaled down |
| Tablet | 768px | 645px | 2 | 72px | 16px | 61px | Increased padding; heading size steps up; still 2-column grid |
| Desktop | 1024px | 860px | 2 | 76px | 16px | 82px | Content column widens; grid shift point (still 2 columns measured) |
| Desktop L | 1280px | 950px | 3 | 76px | 16px | 165px | 3-column grid activated; major padding expansion; heading size plateaus |
| Desktop XL | 1440px | 1069px | 3 | 76px | 16px | 185px | Max content width reached (1069px); section padding maxes out (185px) |

**Breakpoint Logic:**
- **Mobile → Tablet (375px → 768px):** Section padding-x increases from 24px to 61px; heading size steps from ~52px to ~72px; content column grows from 351px to 645px.
- **Tablet → Desktop (768px → 1024px):** Heading reaches 76px; padding-x increases to 82px; grid remains 2 columns.
- **Desktop → Desktop L (1024px → 1280px):** Grid shifts to 3 columns; section padding-x jumps to 165px (major expansion); content column now 950px.
- **Desktop L → Desktop XL (1280px → 1440px):** Final refinement; max width capped at 1069px; padding-x increases slightly to 185px.

### Touch Targets

- **Minimum size:** 44px × 44px (buttons, links, interactive elements)
- **Measured sizes:**
  - Primary button: 50px height (exceeds 44px; compliant)
  - Secondary button: 47px height (compliant)
  - Badges: 24px height (borderline; use large touch area if clickable)
  - Nav links: 36px height (measured; below 44px; consider padding if mobile-primary)
- **Spacing between targets:** `{spacing.md}` (16px) minimum; larger on mobile (`{spacing.lg}` / 20px) preferred to prevent mis-taps.

### Collapsing Strategy

- **Horizontal inset scales, not grid:** Section padding-x increases dramatically with viewport (24px → 185px); grid column count only changes at 1280px.
- **Typography scales linearly:** Display/heading sizes grow from mobile to tablet, plateau at desktop. Body copy stays `{typography.body-sm}` / `{typography.body-md}` across all sizes (16–20px).
- **Two-column mobile & tablet; 2–3 column desktop:** No collapsing to single column at any breakpoint. Minimum is 2 columns (375px–1024px); 3 columns unlock at 1280px+.
- **Navigation collapses to toggle (hamburger).** Nav links hidden on mobile/tablet (≤ 1024px); toggle button appears. No measured breakpoint for nav re-expansion provided; assume links reappear at 1280px+ or via modal/drawer.
- **Hero section text centralizes.** At smallest viewport (375px), hero padding-x is 24px per side; at largest (1440px), padding-x reaches 185px, effectively centring the text. Banner height and aspect ratio may shift to maintain readability.
- **Images and cards scale with container.** No fixed widths; cards expand to fill grid cell width. Border-radius remains constant (`{rounded.none}` for cards, `{rounded.full}` for badges).

## 9. Agent Prompt Guide

### Quick Color Reference

- **Primary CTA & Accent:** Brand Accent (`{colors.accent}` — `#0047FF`); Primary Text (`{colors.primary}` — `#FFFFFF`)
- **Background:** Canvas (`{colors.canvas}` — `#0B0B0B`); Surface Alt (`{colors.surface-alt}` — `#3139FB` for feature bands)
- **Heading & Primary Text:** Primary (`{colors.primary}` — `#FFFFFF`)
- **Body Copy:** Body (`{colors.body}` — `#FFFCEC` on light; Primary on dark)
- **Secondary & Muted:** Muted (`{colors.muted}` — `#9F9F9F`); Faint (`{colors.faint}` — `#7F7F7F`)
- **Borders & Dividers:** Hairline (`{colors.hairline}` — `#000000`)
- **On Brand Surfaces:** On Primary (`{colors.on-primary}` — `#222222`)

### Iteration Guide

1. **Use ABC Oracle or system fonts only.** ABC Oracle (`{typography.body-md}`, `{typography.heading-sm}`, etc.) for brand copy; -apple-system (`{typography.button-lg}`, etc.) for UI buttons and controls. Never mix unsanctioned fonts.
2. **Preserve negative letter-spacing on display sizes.** All headline roles have explicit tracking (e.g. `{typography.display-xl}` = -2.43px). Do not round to 0; the compression is intentional.
3. **Set button padding & radius per variant.** Primary button: `14px 24px 16px 24px`, `{rounded.sm}` (12px). Secondary: `8px 16px`, `{rounded.xs}` (10px). Ghost: `8px 0px`, transparent background.
4. **Apply colour-blocking for elevation, not shadows.** Use background colour changes (canvas → surface-alt) to define zones. Reserve `{shadows.sm}` (`rgba(0, 0, 0, 0.1) 0px 5px 5px 0px`) for hover states only.
5. **Grid is 2 columns at 375px–1024px; 3 at 1280px+.** Never force more columns on mobile. Scale section padding-x (24px → 185px) instead to manage horizontal flow.
6. **Focus states: Outline 2px solid `var(--accent)`.** No shadow, no inset ring. Always outline on focus-visible; pair with hover colour shift if needed.
7. **Badges use `{rounded.full}` (9999px); cards use `{rounded.none}` (0px).** This contrast is structural; do not apply pill shapes to containers.
8. **Disabled state: opacity 0.40, pointer-events none.** No colour change; opacity alone signals disabled state alongside cursor: not-allowed.
9. **Section padding scales: `{spacing.band}` (48px) vertical; `{spacing.xl}` → `{spacing.xxxl}` (24px–36px) horizontal on mobile; 165–185px on desktop.**
10. **Opacity scale: 0.12 (button fill), 0.20 (borders), 0.30 (dividers), 0.40 (disabled), 0.60 (overlays).** Use these levels for transparency; do not invent intermediate values.

## 10. Known Gaps

- **Semantic colour ramp (error/success/warning) not measured.** The site does not expose error, success, warning, or info states in its CSS or markup across the 6 analysed pages. If semantic colours are required, they must be defined separately or extracted from authenticated/form-heavy sections not visited.
- **Interaction states not exhaustively captured.** The extraction recorded observed `:hover`, `:focus`, `:focus-visible`, `:active`, and `:disabled` states, but may have missed states like `:visited` (links), `:invalid` (form validation), or `:loading` (async UI). Surfaces behind authentication were not visited.
- **Unassigned decorative colours (4 total).** `{colors.accent-1}` (`#6E5DBF`), `{colors.accent-2}` (`#2702C2`), and `{colors.accent-3}` (`#3C3C43`) have no measured role and are noted as decorative only. If they serve a purpose (e.g. brand secondary palette, illustration, animated effects), that role was not evident in the measured styles.
- **Navigation collapse breakpoint not explicitly measured.** The extraction shows nav links "visible: 0" at 375px–1280px (menu toggle active) but does not specify at which viewport nav links return to inline layout. Assume 1280px or larger, or implement a drawer/modal pattern for all mobile sizes.
- **Light/dark mode not present.** This extraction represents one theme (dark-on-dark with white text). A derived light theme was not measured; if the site supports dark mode, it was not activated during extraction.
- **Letter-spacing on some roles left unmeasured.** A few typography entries (e.g. `{typography.heading-xl}`, `{typography.heading-md}`, `{typography.button-md}`) show `letter-spacing: 0px` or are marked "not measured." For these, assume 0px tracking (system default) unless a pattern is evident (e.g. all ABC Oracle faces get negative tracking).
- **Modal / overlay patterns not extracted.** No explicit z-index for modals or full-screen overlays was captured. If modals are needed, assume z-index > 100 and use a semi-transparent backdrop with `rgba(0, 0, 0, 0.6)` or similar opacity level from the scale.
- **Form states and input styling partially missing.** Only button interaction states were fully captured. Text inputs, checkboxes, selects, and other form elements may have distinct styling not reflected in this document; extract those separately if a form-heavy section is visited.
- **Gradient backgrounds recorded as-is but not fully catalogued by semantic role.** Seven gradient definitions were extracted (on section backgrounds). These are decorative and tied to specific visual sections rather than semantic roles; reuse them only in context (e.g. hero band gradients) or adapt them to new backgrounds using the same colour families and opacity levels.
- **Animation / transition timings not measured.** CSS transitions, animations, and motion timings (e.g. micro-interactions on hover) were not captured in detail. If motion is critical, re-inspect the site or the extracted component data for `transform` and `opacity` properties, which signal where motion likely occurs.