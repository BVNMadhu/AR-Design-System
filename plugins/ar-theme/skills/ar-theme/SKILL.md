---
# ar-theme skill
name: ar-theme
description: >
  Applies the Abhinava Rizel Copper Glass design system (copper/glass/dark-mode
  theme, brand images, and layout patterns) to the current project. Use whenever
  the user wants to start or restyle an app with the AR brand / "same UI as the SC
  portal" / "copper theme" / "glass effect" / "AR theme" / "the design system", or
  asks to scaffold an AR-branded homepage, sidebar, or page. Bundles everything it
  needs — no external paths.
---

# AR Theme — Copper Glass Design System

All assets live in **this skill's own `assets/` folder** (resolve them relative to
the directory this SKILL.md is in — never a hardcoded user path). Inventory:
`assets/ar-theme.css`, `assets/ar-design-reference.html`, `assets/dark-mode-toggle.md`,
`assets/images/*`, `assets/patterns/*.html`, `assets/patterns/homepage/{1-cinematic,2-centered-hero,3-split,4-minimal}.html`.

## Step 1 — Copy the theme CSS
Choose the target by project layout: `src/` → `src/ar-theme.css`; else `styles/` or
`css/` → there; else project root. Copy `assets/ar-theme.css` to that location.

## Step 2 — Wire the import
Add as the FIRST line of the project's main CSS entry (priority: `src/index.css`,
`src/main.css`, `src/App.css`, root `index.css`, or the first CSS imported by
`main.jsx`/`main.tsx`/`index.js`):
`@import './ar-theme.css';`  (adjust the relative path to where you copied it).

## Step 3 — Background + dark mode
Add `ar-bg-light` (or `ar-bg-dark`) to the root element (`<body>`/`#root`/top layout).
If the project wants a toggle, copy `assets/dark-mode-toggle.md`'s snippet (dark mode =
`dark` class on `<html>`; tokens switch automatically).

## Step 4 — Images (on request)
Copy needed files from `assets/images/` into the project (e.g. `src/assets/` or
`public/`) and reference them. `logo-mark.svg`/`logo-full.svg` use `currentColor` —
set CSS `color` to theme them.

## Step 5 — Layout pattern (on request)
Offer: sidebar shell, page header, card grid, or a homepage (4 variants —
cinematic / centered-hero / split / minimal). Copy the chosen `assets/patterns/...`
file, adapt HTML→JSX if needed (`class=`→`className=`), and fix relative image paths
to the project's locations.

## Step 6 — Summarize
Tell the user what's available: classes (`.glass`, `.btn-copper`, `.btn-copper-live`,
`.tag*`, `.inp`/`.lbl`, `.navbtn`/`.active`, `.sidebar`, `.ar-bg-light`/`.ar-bg-dark`,
`.grad-copper`, `.h-display`, `.font-mono`, `.banner`, `table.grid`, `.modalwrap`,
`.rubber-stamp`+`.stamp-*`, `.chipfile`, `.pulse`/`.row-fade`/`.shake`), the bundled
images, the homepage variants, and that `assets/ar-design-reference.html` shows it all.

## Notes
- The sidebar (`.sidebar`) is always dark by design, in both themes.
- Vanilla CSS — coexists with Tailwind. Fonts (Inter + JetBrains Mono) load via the
  CSS `@import` automatically.
- For a hero image use `.banner` + `.bg` + `.ar-veil`, text on the darker side.
