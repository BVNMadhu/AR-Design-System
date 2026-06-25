# AR Design System — Shareable, Versioned Claude Code Plugin

**Date:** 2026-06-25
**Status:** Approved design — ready for implementation planning
**Source of truth:** existing `ar-design-system/` folder (`ar-theme.css`, `ar-design-reference.html`, `README.md`), the portal's brand assets + landing layout in `ar-sc-portal - Copy/src/App.jsx`, and brainstorming decisions (2026-06-25).
**Builds on / replaces:** the personal `~/.claude/skills/ar-theme/SKILL.md` skill (which hardcodes a machine-specific source path and cannot be shared).
**Note:** This is a **separate deliverable** from the SC Portal. The spec lives here for continuity with the project's SDD history; the implementation happens in the sibling `ar-design-system/` folder, which becomes its own public GitHub repo.

---

## 1. Overview

Package the portal's **Copper Glass** design system as a **self-contained, shareable, versioned Claude Code plugin** so the author and coworkers get the *exact same theme* across every app they build.

The existing `ar-design-system/` folder becomes a **public GitHub repo that is simultaneously (a) the source of truth and (b) a Claude plugin marketplace**. Inside it lives one plugin, `ar-theme`, which carries the CSS, brand images, layout patterns, and a visual reference page **within itself** — no machine-specific paths. Coworkers (all on Claude Code / Cowork) install it through Claude Code; Claude then applies the theme and, on request, scaffolds layout patterns (including a homepage with variants) into whatever they are building.

**Updates are fully manual and versioned** — nothing auto-propagates to already-built apps. The author edits the theme, bumps the version, pushes + tags + attaches a release zip; coworkers update *only when told*. This is a deliberate choice: live/CDN auto-update was rejected as too risky (one bad edit would silently affect every app at once).

## 2. Goals & Non-Goals

### Goals
- **Shareable** — coworkers install with zero machine-specific setup; the plugin is self-contained.
- **Identical theme everywhere** — same tokens, classes, fonts, images, and layout patterns for everyone.
- **Light + dark** — both themes ship and are demonstrated; a drop-in toggle is included.
- **Brand images bundled** — the portal's logos, cover, motor photos, copper texture, and favicons travel with the plugin as real files.
- **Layout/UX patterns** — sidebar shell, page header, glass card grid, and a **homepage with 4 variants**.
- **Versioned, manual distribution** — GitHub repo/marketplace as primary; release zip for non-git coworkers.
- **Single source of truth** — the author edits one place; new versions are explicit, reviewable releases.

### Non-Goals
- **Auto-update to deployed apps** — explicitly rejected (risk). No CDN, no npm live dependency, no marketplace auto-update of apps. Updates reach apps only when someone re-runs/refreshes deliberately.
- **React component library** — out for v1. The deliverable is framework-agnostic CSS + HTML/JSX-adaptable snippets, not a `@ar/react` package. (Future idea.)
- **Self-hosted fonts** — out for v1. The CSS keeps the existing Google Fonts `@import` (an existing external dependency). May self-host later.
- **Re-theming the portal** — the portal is the *source*; this project does not modify the portal beyond reading from it.
- **Backend / secrets** — none. Pure static assets + skill instructions.

## 3. Distribution architecture

```
ar-design-system/                          ← PUBLIC GitHub repo: source of truth + Claude marketplace
├── .claude-plugin/
│   └── marketplace.json                   ← marketplace manifest listing the ar-theme plugin
├── plugins/
│   └── ar-theme/                          ← the plugin
│       ├── .claude-plugin/
│       │   └── plugin.json                ← name, version (semver), description, author, homepage
│       └── skills/
│           └── ar-theme/
│               ├── SKILL.md               ← self-contained instructions (copies from its own dir)
│               └── assets/
│                   ├── ar-theme.css                 ← the design system (light + dark)
│                   ├── dark-mode-toggle.md          ← drop-in toggle button + 3-line JS
│                   ├── ar-design-reference.html      ← visual showcase (light + dark side-by-side)
│                   ├── images/
│                   │   ├── logo-mark.svg             ← from inline LOGO_MARK (currentColor)
│                   │   ├── logo-full.svg             ← from inline LOGO_FULL (currentColor)
│                   │   ├── cover.png                 ← landing cover (≈1.4 MB)
│                   │   ├── bg-copper.jpg             ← decoded from inline IMG_COPPER
│                   │   ├── motor-light.jpg           ← decoded from inline IMG_MOTOR
│                   │   ├── motor-dark.jpg            ← decoded from inline IMG_MOTOR_D
│                   │   ├── favicon.svg
│                   │   └── icons.svg
│                   └── patterns/
│                       ├── sidebar-shell.html        ← dark nav + .navbtn
│                       ├── page-header.html          ← command-deck header
│                       ├── card-grid.html            ← glass card grid
│                       └── homepage/
│                           ├── 1-cinematic.html      ← portal's full-bleed landing
│                           ├── 2-centered-hero.html
│                           ├── 3-split.html
│                           └── 4-minimal.html
├── README.md                              ← humans: what it is, install (git + zip), update steps, class list
├── CHANGELOG.md                           ← version history (1.0.0 …)
├── .gitignore
└── scripts/
    └── make-release-zip.mjs               ← builds the distributable zip of plugins/ar-theme/
```

**Three install paths, all manual:**
1. **Git/marketplace (primary):** coworker runs `/plugin marketplace add BVNMadhu/ar-design-system` once, then `/plugin install ar-theme`. Updates via `/plugin update ar-theme` *when the author says a new version is out*.
2. **Release zip (no git):** coworker downloads the zip attached to a GitHub release and drops the `ar-theme/` skill folder into their local Claude skills/plugins directory.
3. **Author's own machine:** the local `ar-design-system/` working copy is the editing surface; the author can also install it locally to dogfood.

> Exact `marketplace.json` and `plugin.json` field schemas will be validated against current Claude Code plugin docs during implementation (Task 1). The tree above reflects the standard layout; field names are confirmed before first commit.

## 4. The self-contained fix (the core change)

Today's skill breaks for anyone but the author because it copies from `C:\Users\BVNMadhu\Documents\AR AI Projects\ar-design-system\ar-theme.css`. The plugin **bundles every asset inside the skill's own `assets/` folder**, and `SKILL.md` instructs Claude to copy from **its own base directory** — the path Claude is given when the skill loads — never a hardcoded user path. This single change is what makes the theme portable across machines and installs.

## 5. Contents

### 5.1 Theme CSS — light + dark, faithful superset of the portal (`ar-theme.css`)

**Decision (2026-06-25):** the standalone `ar-theme.css` is a *partial, older snapshot* of the portal — it has the buttons/glass/animations but is **missing several signature components**. The shipped theme is reconciled **up to a faithful superset of the portal's LIVE CSS** (the `const CSS` block in `src/App.jsx`), so coworkers' apps actually look like the portal. **The portal's live CSS is the source of truth**; `ar-theme.css` is the standalone, drift-corrected output.

**Already present (keep):** tokens; `.glass` / `.glass-hi` (backdrop blur 30px / saturate 190% + inset highlight + light/dark shadows); `.btn` / `.btn-copper` / **`.btn-copper-live`** (`copperFlow` + `copperSheen` sweep) / `.btn-red` / `.btn-green` / `.btn-ghost`; `.tag*`; `.inp` / `.lbl`; `.navbtn` / `.navbtn.active`; `.sidebar`; `.ar-bg-light` / `.ar-bg-dark`; `.grad-copper` (animated copper text); `.h-display`; `.font-mono`; `.pulse` / `.row-fade` / `.scale-in`; scrollbar; `.ar-veil`; reduced-motion; full `.dark, [data-theme="dark"]` override block.

**Added from the portal's live CSS (the missing pieces):**
- **`.rubber-stamp`** + `.stamp-approved` / `.stamp-rejected` / `.stamp-pending` / `.stamp-escalated` / `.stamp-info` — rotated decision-stamp badges.
- **`.banner`** + `.banner .bg` / `.banner .veil` / `.banner .inner` — the hero cover-image banner (pairs with `.ar-veil`).
- **`table.grid`** — card-style data table (rows as floating cards, hover-lift).
- **`.modalwrap`** — full-screen modal overlay with `backdrop-filter: blur(20px)`.
- **`.shake`** / `@keyframes shakeX` — error-shake animation.
- **`.neon-c/r/a/g/m`** — semantic text-color helpers; **`.chipfile`** — file-attachment chips; print styles (`.print-expanded` + print media query).

**Naming reconciliation:** the portal's live names are legacy/internal (`.btn-cyan`, `.grad-anim`, `.rowfade`, `.navbtn.on`, `.side`, scoped under `.scp-root`). The bundled theme standardizes on the **clean public names** (`.btn-copper`, `.grad-copper`, `.row-fade`, `.navbtn.active`, `.sidebar`, global) and **drops the `.scp-root` scoping** so the classes work in any app. Every effect is preserved 1:1 under the clean name. Light + dark are provided for all components, including the added ones.

### 5.2 Dark-mode toggle helper (`dark-mode-toggle.md`)
A tiny drop-in: a button (Sun/Moon) + the canonical toggle:
```js
document.documentElement.classList.toggle('dark')
```
plus optional `localStorage` persistence and a "respect system preference" one-liner. The skill offers to wire this when a project wants a toggle.

### 5.3 Brand images (`images/`)
Extracted from the portal into real files so they travel with the plugin:
- **Inline SVG → file:** `LOGO_MARK` → `logo-mark.svg`, `LOGO_FULL` → `logo-full.svg` (kept as `currentColor` so they adapt to text color / theme).
- **base64 JPEG → file:** `IMG_COPPER` → `bg-copper.jpg`, `IMG_MOTOR` → `motor-light.jpg`, `IMG_MOTOR_D` → `motor-dark.jpg` (decoded during implementation).
- **Copied as-is:** `src/assets/cover.png` → `cover.png`; `public/favicon.svg`, `public/icons.svg`.
- A short `images/README` notes each image's origin and intended use (cover = landing hero; motor light/dark = section backdrops; copper = texture; logos = brand).
- **Public-repo note:** these brand/product images become publicly visible (author chose public + asked to include them — accepted).

### 5.4 Layout / UX patterns (`patterns/`)
Translated from the portal's real markup into clean, reusable snippets built on the theme classes (inline styles in `App.jsx` are converted to classes/variables where practical). **Legacy class names in the extracted markup are rewritten to the canonical public names** from §5.1 (`.rowfade`→`.row-fade`, `.grad-anim`→`.grad-copper`, `.btn-cyan`→`.btn-copper`, `.navbtn.on`→`.navbtn.active`, `.side`→`.sidebar`) so every pattern matches the bundled CSS. Each snippet is plain HTML with a short comment header on how to adapt to JSX.
- `sidebar-shell.html` — the always-dark sidebar + `.navbtn`/`.navbtn.active`.
- `page-header.html` — the command-deck page header (title, `.h-display`, action buttons, tags).
- `card-grid.html` — responsive `.glass` card grid.
- **`homepage/` — 4 variants:**
  1. `1-cinematic.html` — the portal's actual landing: full-bleed `cover.png` bleeding bottom-left, `logo-full` top-left + theme toggle top-right, right-aligned headline ("Run with Precision." style) with eyebrow + subhead + `.btn-copper-live` CTA, transitioning to a centered glass sign-in card with `logo-mark`.
  2. `2-centered-hero.html` — logo + headline + CTA centered over a mesh-gradient (or photo) background.
  3. `3-split.html` — image on one side, content (headline/CTA/form) on the other.
  4. `4-minimal.html` — logo + headline + CTA on `.ar-bg-light`/`.ar-bg-dark`, no photo.
  - All four work in light and dark and reference the bundled images via relative paths.

### 5.5 Visual reference (`ar-design-reference.html`)
The existing showcase, updated to **demonstrate light and dark together** (side-by-side or a toggle), and to include the bundled images, a thumbnail of each homepage variant, **and every component added in §5.1** (rubber-stamp badges, hero banner, `table.grid`, modal overlay, shake, neon helpers, chips). Opening this file in a browser is the fastest way for a coworker to see everything available — and it doubles as the visual regression check that nothing was lost in the superset reconciliation.

## 6. Skill behavior (what Claude does when `ar-theme` is invoked)

1. **Locate own assets** — resolve the skill's own base directory; all copies come from `<skill>/assets/`.
2. **Inspect the target project** — framework (React/Vite, plain HTML, etc.) and CSS entry point.
3. **Copy the theme** — `ar-theme.css` into `src/` → `styles/` → root (first that fits).
4. **Wire the import** — `@import './ar-theme.css';` as the first line of the entry CSS (path-adjusted).
5. **Apply the background** — `.ar-bg-light` / `.ar-bg-dark` on the root; offer the dark-mode toggle helper.
6. **On request — images** — copy selected images from `assets/images/` into the project and reference them.
7. **On request — patterns** — drop in a chosen pattern (sidebar / header / card grid / a homepage variant), adapting HTML↔JSX to the project and fixing relative image paths.
8. **Summarize** — list the available classes, images, patterns, and the toggle, and point to the reference page.

The skill degrades gracefully: theme-only is the minimum; images and patterns are opt-in per project.

## 7. Versioning & update workflow

- **Version** lives in `plugin.json` (semver), starting at **1.0.0**, mirrored in `CHANGELOG.md`.
- **Ship an update:** edit assets → bump `plugin.json` version + `CHANGELOG.md` → commit → `git tag vX.Y.Z` → push → create a GitHub release → run `scripts/make-release-zip.mjs` and attach the zip.
- **Coworkers (git):** `/plugin update ar-theme` *only when notified*.
- **Coworkers (zip):** download the new release zip, replace the old folder.
- Nothing updates automatically; every change is an explicit, reviewable release.

## 8. Migration & repo setup

- **`git init`** the existing `ar-design-system/` folder; restructure it into the layout in §3 (move `ar-theme.css`, `ar-design-reference.html` under the plugin; add manifests, patterns, images, scripts, README/CHANGELOG).
- **Create the public GitHub repo** `BVNMadhu/ar-design-system` and push.
- **Retire the old personal skill:** once the plugin is installed locally, delete `~/.claude/skills/ar-theme/` so there is no duplicate `ar-theme` skill name collision. (Document this in README so the author remembers.)

## 9. Dependencies & coupling

- **No runtime/network coupling for consumer apps** — the CSS and images are copied in; apps depend on neither the author nor the network at runtime.
- **Fonts** — the CSS keeps the Google Fonts `@import` (Inter + JetBrains Mono). This is an existing external fetch; acceptable for v1, self-hostable later.
- **Asset weight** — `cover.png` (~1.4 MB) plus decoded JPEGs make the plugin a few MB; the release zip is a few MB. Acceptable for a design-system plugin.
- **Build tooling** — none required in consumer apps beyond a CSS `@import`. `scripts/make-release-zip.mjs` runs only on the author's machine (Node, no extra deps if it uses built-ins or a single zip lib — confirmed at implementation).

## 10. Verification plan

Evidence captured before claiming done:
1. **Manifests parse** — `marketplace.json` + `plugin.json` are valid JSON and conform to the Claude Code schema.
2. **Marketplace loads** — `/plugin marketplace add <local path>` then `/plugin install ar-theme` succeeds; the `ar-theme` skill appears.
3. **Skill applies** — run the skill against a scratch project: `ar-theme.css` copied, `@import` wired, `.ar-bg-*` applied; project still builds.
4. **Images present & valid** — extracted SVGs render; decoded JPEGs open; `cover.png` matches the portal.
5. **Patterns render** — each pattern (incl. all 4 homepage variants) renders in a browser in **both light and dark**.
6. **Reference page / superset parity** — `ar-design-reference.html` opens and shows **all** components in both themes, including the added ones (rubber-stamp badges, banner, `table.grid`, modal, shake, neon, chips); visually confirm each matches the portal so nothing was lost in reconciliation.
7. **Zip path** — `make-release-zip.mjs` produces a zip that installs as a drop-in.

## 11. Open items / future ideas

- **React component kit** (`@ar/react`) on top of the CSS — deferred (non-goal v1).
- **Self-hosted fonts** — bundle Inter + JetBrains Mono to drop the Google Fonts dependency.
- **More patterns** — modal/popover (`.glass-hi`), tables, empty states, toast/notification.
- **Optional CDN path** — if the team ever wants opt-in live updates for low-risk apps, a pinned `@vMAJOR` jsDelivr link could be added *as an alternative*, never the default.
- **Automated release** — a GitHub Action to build the zip + draft the release on tag push.

---

## Appendix A — Source references (portal)
- **Theme CSS — source of truth = portal `src/App.jsx` `const CSS` block** (~lines 37–245). The standalone `ar-design-system/ar-theme.css` is the drift-corrected, clean-named output; the portal block is authoritative and includes the superset components below.
- Added components (in the portal `CSS` block): `.rubber-stamp`/`.stamp-*`, `.banner`/`.bg`/`.veil`/`.inner`, `table.grid`, `.modalwrap`, `.shake`/`shakeX`, `.neon-*`, `.chipfile`, `.print-expanded`.
- Brand assets: `src/App.jsx` — `LOGO_MARK`, `LOGO_FULL`, `IMG_COPPER`, `IMG_MOTOR`, `IMG_MOTOR_D`; `import IMG_COVER from "./assets/cover.png"`; `public/favicon.svg`, `public/icons.svg`.
- Homepage layout: `src/App.jsx` `Login` component (`/* LANDING + LOGIN (cinematic dark stage) */`).
- Sidebar / header / cards: `src/App.jsx` nav + dashboard regions, plus `ar-theme.css` `.sidebar`/`.navbtn`/`.glass`.
