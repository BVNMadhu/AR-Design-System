# AR Design System Plugin — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Package the portal's Copper Glass design system as a self-contained, versioned, shareable Claude Code plugin distributed via a public GitHub repo (that doubles as a plugin marketplace) plus a release zip.

**Architecture:** A new public git repo `ar-design-system` is both the source of truth and a Claude plugin marketplace. It contains one plugin, `ar-theme`, whose skill (`skills/ar-theme/SKILL.md`) bundles all assets (CSS, brand images, layout patterns, reference page) inside its own `assets/` folder and copies them from its **own base directory** into target projects — no machine-specific paths. The theme CSS is a faithful **superset** of the portal's live CSS (the `const CSS` block in the portal's `App.jsx`), reconciled to clean public class names and de-scoped from `.scp-root`.

**Tech Stack:** Static assets (CSS, HTML, SVG, JPEG, PNG), Markdown (SKILL.md), JSON manifests, one Node ESM extraction script, one PowerShell packaging script. No build step, no runtime dependency in consumer apps (except the existing Google Fonts `@import`).

## Global Constraints

- **Source of truth = portal live CSS:** `C:\Users\BVNMadhu\Documents\AR AI Projects\ar-sc-portal - Copy\src\App.jsx`, the `const CSS = \`…\`;` block (≈ lines 37–245). The bundled `ar-theme.css` must reproduce every effect there.
- **Target repo (all new files created here):** `C:\Users\BVNMadhu\Documents\AR AI Projects\ar-design-system\` (exists, not yet a git repo; currently holds `ar-theme.css`, `ar-design-reference.html`, `README.md` — these get restructured/superseded).
- **Canonical public class names** (the portal's internal/legacy names on the LEFT are renamed to the RIGHT everywhere — CSS and patterns): `.btn-cyan`→`.btn-copper`, `.grad-anim`→`.grad-copper`, `.rowfade`→`.row-fade`, `.navbtn.on`→`.navbtn.active`, `.side`→`.sidebar`. Internal `@keyframes` names may stay (`scpPulse`/`arPulse` etc.) — they are not part of the public API.
- **De-scope:** drop the `.scp-root` ancestor scoping; classes must work globally. Light is `:root`; dark is `.dark, [data-theme="dark"]`.
- **Plugin name:** `ar-theme`. **Marketplace name:** `ar-design-system`. **Author:** `{ "name": "Abhinava Rizel" }`. **Version starts at `1.0.0`** (in `plugin.json`, mirrored in `CHANGELOG.md`).
- **Manifest schemas** (verified against installed plugins):
  - `plugin.json`: `{ name, version, description, author:{name}, homepage?, repository?, license?, keywords? }`
  - `marketplace.json`: `{ name, owner:{name}, plugins:[ { name, displayName, source, description } ] }` where `source` is a repo-relative path.
- **Skill location inside the plugin:** `plugins/ar-theme/skills/ar-theme/SKILL.md` (skills live at `<plugin>/skills/<name>/SKILL.md`).
- **Commit after every task.** Keep each commit self-contained.
- **Two project folders are involved:** READ from the portal (`ar-sc-portal - Copy`), WRITE to `ar-design-system`. Never modify the portal.

## File Structure (target: `ar-design-system/`)

```
ar-design-system/
├── .claude-plugin/marketplace.json                 # T1 — marketplace manifest
├── plugins/ar-theme/
│   ├── .claude-plugin/plugin.json                  # T1 — plugin manifest
│   └── skills/ar-theme/
│       ├── SKILL.md                                # T7 — self-contained skill
│       └── assets/
│           ├── ar-theme.css                        # T2 — superset theme (light+dark)
│           ├── dark-mode-toggle.md                 # T7 — drop-in toggle helper
│           ├── ar-design-reference.html            # T6 — visual showcase (both themes)
│           ├── images/                             # T3
│           │   ├── logo-mark.svg  logo-full.svg
│           │   ├── cover.png  bg-copper.jpg  motor-light.jpg  motor-dark.jpg
│           │   ├── favicon.svg  icons.svg
│           │   └── README.md
│           └── patterns/                           # T4 / T5
│               ├── sidebar-shell.html
│               ├── page-header.html
│               ├── card-grid.html
│               └── homepage/
│                   ├── 1-cinematic.html
│                   ├── 2-centered-hero.html
│                   ├── 3-split.html
│                   └── 4-minimal.html
├── scripts/
│   ├── extract-images.mjs                          # T3 — one-time asset extractor
│   └── make-release-zip.ps1                        # T8 — packaging
├── README.md                                       # T8 — humans
├── CHANGELOG.md                                    # T8 — version history
└── .gitignore                                      # T1
```

> **Path note for all commands:** paths contain spaces and `- Copy`. In Bash, set once per shell:
> `DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"` and
> `SRC="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-sc-portal - Copy"`, then quote: `"$DS/..."`.

---

### Task 1: Repo scaffold + manifests + git init

**Files:**
- Create: `ar-design-system/.gitignore`
- Create: `ar-design-system/.claude-plugin/marketplace.json`
- Create: `ar-design-system/plugins/ar-theme/.claude-plugin/plugin.json`

**Produces (consumed by later tasks):** plugin name `ar-theme`, marketplace name `ar-design-system`, plugin source path `./plugins/ar-theme`, skill path `plugins/ar-theme/skills/ar-theme/`.

- [ ] **Step 1: Initialize the repo and create the directory tree**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
cd "$DS"
git init
mkdir -p .claude-plugin plugins/ar-theme/.claude-plugin "plugins/ar-theme/skills/ar-theme/assets/images" "plugins/ar-theme/skills/ar-theme/assets/patterns/homepage" scripts
```

- [ ] **Step 2: Write `.gitignore`**

Create `ar-design-system/.gitignore`:
```gitignore
# OS / editor
.DS_Store
Thumbs.db
# Release artifacts
/dist/
*.zip
# Node (only if a script ever needs deps)
node_modules/
```

- [ ] **Step 3: Write the plugin manifest**

Create `ar-design-system/plugins/ar-theme/.claude-plugin/plugin.json`:
```json
{
  "name": "ar-theme",
  "version": "1.0.0",
  "description": "Abhinava Rizel Copper Glass design system — copper/glass/dark-mode theme, brand assets, and layout patterns for any app. Same UI/UX as the SC Portal.",
  "author": { "name": "Abhinava Rizel" },
  "homepage": "https://github.com/BVNMadhu/ar-design-system",
  "repository": "https://github.com/BVNMadhu/ar-design-system",
  "license": "UNLICENSED",
  "keywords": ["design-system", "theme", "copper", "glassmorphism", "dark-mode", "ar", "abhinava-rizel"]
}
```

- [ ] **Step 4: Write the marketplace manifest**

Create `ar-design-system/.claude-plugin/marketplace.json`:
```json
{
  "name": "ar-design-system",
  "owner": { "name": "Abhinava Rizel" },
  "plugins": [
    {
      "name": "ar-theme",
      "displayName": "AR Theme — Copper Glass",
      "source": "./plugins/ar-theme",
      "description": "Apply the Abhinava Rizel Copper Glass design system (copper/glass/dark-mode theme + brand assets + layout patterns) to any project."
    }
  ]
}
```

- [ ] **Step 5: Verify both manifests are valid JSON**

```bash
node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8')); console.log('plugin.json OK')" "$DS/plugins/ar-theme/.claude-plugin/plugin.json"
node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8')); console.log('marketplace.json OK')" "$DS/.claude-plugin/marketplace.json"
```
Expected: `plugin.json OK` then `marketplace.json OK`.

- [ ] **Step 6: Commit**

```bash
cd "$DS"
git add -A
git commit -m "chore: scaffold ar-design-system repo + ar-theme plugin manifests"
```

---

### Task 2: Theme CSS — faithful superset (`ar-theme.css`)

Build the bundled theme by taking the existing clean-named standalone file as the base and **appending the components it is missing** from the portal's live CSS, de-scoped and renamed.

**Files:**
- Source (read): `ar-design-system/ar-theme.css` (current standalone — already clean-named base) and the portal `App.jsx` CSS block (authoritative).
- Create: `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/ar-theme.css`

**Produces (the public class API consumed by T4/T5/T6/T7):** tokens (`--copper`, `--glass`, `--ink`, `--dim`, `--line`, `--field`, `--cat-*`, `--ease` …); `.glass`/`.glass-hi`; `.btn`/`.btn-copper`/`.btn-copper-live`/`.btn-red`/`.btn-green`/`.btn-ghost`; `.tag`+variants; `.inp`/`.lbl`; `.navbtn`/`.navbtn.active`/`.sidebar`; `.ar-bg-light`/`.ar-bg-dark`/`.ar-veil`; `.grad-copper`/`.h-display`/`.font-mono`/`.pulse`/`.row-fade`/`.scale-in`/`.shake`; `.neon-c/r/a/g/m`; `.banner`+`.bg`/`.veil`/`.inner`; `.chipfile`/`.logo-mark`; `table.grid`; `.modalwrap`; `.rubber-stamp`+`.stamp-approved/rejected/pending/escalated/info`; `.print-expanded`.

- [ ] **Step 1: Copy the standalone file as the base**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
cp "$DS/ar-theme.css" "$DS/plugins/ar-theme/skills/ar-theme/assets/ar-theme.css"
```
This base already has (clean names, `:root`/`.dark` scoping): tokens, `.glass`/`.glass-hi`, all buttons incl. `.btn-copper-live` (copperFlow+copperSheen), `.tag*`, `.inp`/`.lbl`, `.navbtn`/`.navbtn.active`/`.sidebar`, `.ar-bg-light`/`.ar-bg-dark`/`.ar-veil`, `.grad-copper`, `.h-display`, `.font-mono`, `.pulse`, `.row-fade`, `.scale-in`, scrollbar, reduced-motion, `--cat-*` tokens.

- [ ] **Step 2: Append the missing superset components**

Append the following block verbatim to the END of `assets/ar-theme.css` (these are the portal components absent from the base, already de-scoped and clean-named):

```css
/* ── Neon text helpers (parity with portal) ───────────────────── */
.neon-c{ color:var(--copper); } .neon-r{ color:var(--red); } .neon-a{ color:var(--amber); }
.neon-g{ color:var(--green); } .neon-m{ color:var(--copper-lo); }

/* ── Shake (error feedback) ──────────────────────────────────── */
.shake{ animation:shakeX .4s ease; }
@keyframes shakeX{ 0%,100%{transform:none} 25%{transform:translateX(-7px)} 75%{transform:translateX(7px)} }

/* ── Hero banner (cover image + veil + content) ──────────────── */
.banner{ position:relative; border-radius:20px; overflow:hidden; min-height:170px; display:flex; align-items:flex-end; box-shadow:0 16px 44px var(--sh); }
.banner .bg{ position:absolute; inset:0; background-size:cover; background-position:center; }
.banner .veil{ position:absolute; inset:0; }
.banner .inner{ position:relative; padding:24px 28px; }

/* ── File chip ───────────────────────────────────────────────── */
.chipfile{ display:inline-flex; align-items:center; gap:7px; padding:5px 10px; border-radius:9px; background:rgba(176,94,43,0.10); border:1px solid rgba(176,94,43,0.32); font-size:12.5px; color:var(--ink); max-width:100%; }
.chipfile .nm{ overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:220px; }

/* ── Logo holder ─────────────────────────────────────────────── */
.logo-mark{ display:inline-flex; }
.logo-mark svg{ width:100%; height:100%; display:block; }

/* ── Card-style data table ───────────────────────────────────── */
table.grid{ width:100%; border-collapse:separate; border-spacing:0 8px; }
table.grid thead th{ position:sticky; top:0; z-index:2; font-family:'Inter',sans-serif; font-weight:600; font-size:11px; letter-spacing:0.08em; text-transform:uppercase; color:var(--dim); text-align:left; padding:12px 16px; background:transparent; border-bottom:none; backdrop-filter:none; }
table.grid tbody tr{ background:var(--field); border-radius:12px; transition:all 0.2s ease; }
table.grid td{ padding:16px; border-top:1px solid var(--line); border-bottom:1px solid var(--line); font-weight:500; vertical-align:middle; transition:all 0.2s ease; }
table.grid td:first-child{ border-left:1px solid var(--line); border-top-left-radius:12px; border-bottom-left-radius:12px; }
table.grid td:last-child{ border-right:1px solid var(--line); border-top-right-radius:12px; border-bottom-right-radius:12px; }
table.grid tbody tr:hover{ background:var(--glass-hi); transform:translateY(-1px); box-shadow:0 4px 12px var(--sh); }
table.grid tbody tr:hover td{ border-color:var(--line-hi); }

/* ── Modal overlay (blurred) ─────────────────────────────────── */
.modalwrap{ position:fixed; inset:0; z-index:120; display:flex; align-items:center; justify-content:center; padding:24px; background:rgba(0,0,0,0.4); backdrop-filter:blur(20px); -webkit-backdrop-filter:blur(20px); animation:rowIn .2s ease; }

/* ── Rubber-stamp decision badges ────────────────────────────── */
.rubber-stamp{ border:4px double currentColor; border-radius:8px; padding:6px 14px; font-size:13.5px; font-weight:900; text-transform:uppercase; display:inline-block; transform:rotate(-10deg); letter-spacing:0.15em; font-family:'Inter',sans-serif; opacity:0.9; box-shadow:0 0 0 3px currentColor inset; background:transparent; user-select:none; }
.stamp-approved{ color:#1e8e68; border-color:#1e8e68; }
.stamp-rejected{ color:#d63b5e; border-color:#d63b5e; }
.stamp-pending{ color:#c8841a; border-color:#c8841a; }
.stamp-escalated{ color:#ff3b5c; border-color:#ff3b5c; }
.stamp-info{ color:#2f88ff; border-color:#2f88ff; }

/* ── Print ───────────────────────────────────────────────────── */
.print-expanded{ display:none !important; }
@media print{
  aside, button, select, textarea, .toast, .no-print, input{ display:none !important; }
  main{ padding:0 !important; max-width:100% !important; }
  body, html{ background:#fff !important; color:#000 !important; }
  .glass{ border:1px solid #ccc !important; background:#fff !important; box-shadow:none !important; color:#000 !important; margin-bottom:20px !important; page-break-inside:avoid; }
  .row-fade{ display:block !important; }
  .print-expanded{ display:block !important; }
}
```

- [ ] **Step 3: Reconcile two parity details in the base section**

In `assets/ar-theme.css`:
1. Add `.shake` to the reduced-motion rule's selector list (so it reads `… .grad-copper, .shake, .btn-copper-live, …`).
2. Ensure the dark glass inset highlight matches the portal: the `.dark .glass, [data-theme="dark"] .glass` rule's `inset 0 1px 0 rgba(255,255,255,0.05)` → change `0.05` to `0.10`.

- [ ] **Step 4: Verify required selectors present, legacy names absent, braces balanced**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
CSS="$DS/plugins/ar-theme/skills/ar-theme/assets/ar-theme.css"
node -e '
const fs=require("fs"); const s=fs.readFileSync(process.argv[1],"utf8");
const need=[".glass",".btn-copper",".btn-copper-live",".tag",".inp",".lbl",".navbtn",".navbtn.active",".sidebar",".ar-bg-light",".ar-bg-dark",".grad-copper",".row-fade",".pulse",".shake",".neon-c",".banner",".chipfile","table.grid",".modalwrap",".rubber-stamp",".stamp-approved",".stamp-rejected",".stamp-pending",".stamp-escalated",".stamp-info",".print-expanded","@keyframes copperFlow","@keyframes copperSheen"];
const banned=[".scp-root",".btn-cyan",".grad-anim",".rowfade",".navbtn.on",".side{"];
const miss=need.filter(n=>!s.includes(n));
const bad=banned.filter(n=>s.includes(n));
const open=(s.match(/{/g)||[]).length, close=(s.match(/}/g)||[]).length;
if(miss.length){console.error("MISSING:",miss);process.exit(1);}
if(bad.length){console.error("LEGACY PRESENT:",bad);process.exit(1);}
if(open!==close){console.error("BRACE MISMATCH",open,close);process.exit(1);}
console.log("ar-theme.css OK — all selectors present, no legacy names, braces balanced ("+open+")");
' "$CSS"
```
Expected: `ar-theme.css OK — …`.

- [ ] **Step 5: Commit**

```bash
cd "$DS"
git add plugins/ar-theme/skills/ar-theme/assets/ar-theme.css
git commit -m "feat(theme): bundle ar-theme.css as faithful superset of portal live CSS"
```

---

### Task 3: Brand images — extract + bundle

Extract the portal's inline SVG logos and base64 JPEGs into real files, copy the file-based images, and document provenance.

**Files:**
- Create: `ar-design-system/scripts/extract-images.mjs`
- Create (outputs): `assets/images/{logo-mark.svg, logo-full.svg, bg-copper.jpg, motor-light.jpg, motor-dark.jpg, cover.png, favicon.svg, icons.svg}`
- Create: `assets/images/README.md`

**Consumes:** portal `App.jsx` consts `LOGO_MARK`, `LOGO_FULL`, `IMG_COPPER`, `IMG_MOTOR`, `IMG_MOTOR_D` (single-line); portal files `src/assets/cover.png`, `public/favicon.svg`, `public/icons.svg`.
**Produces (filenames consumed by T5/T6/T7):** `logo-mark.svg`, `logo-full.svg`, `cover.png`, `bg-copper.jpg`, `motor-light.jpg`, `motor-dark.jpg`, `favicon.svg`, `icons.svg`.

- [ ] **Step 1: Write the extraction script**

Create `ar-design-system/scripts/extract-images.mjs`:
```js
// One-time extractor: pulls brand assets out of the portal's App.jsx into real files.
// Run from the ar-design-system repo root:  node scripts/extract-images.mjs
import { readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { resolve } from 'node:path';

const PORTAL = 'C:/Users/BVNMadhu/Documents/AR AI Projects/ar-sc-portal - Copy';
const OUT = resolve('plugins/ar-theme/skills/ar-theme/assets/images');
const app = readFileSync(resolve(PORTAL, 'src/App.jsx'), 'utf8');

function grabTemplate(name) {
  const m = app.match(new RegExp('const ' + name + ' = `([\\s\\S]*?)`;'));
  if (!m) throw new Error('Not found: ' + name);
  return m[1];
}
function grabDataUrl(name) {
  const m = app.match(new RegExp('const ' + name + ' = "(data:image\\/jpeg;base64,[^"]+)"'));
  if (!m) throw new Error('Not found: ' + name);
  return Buffer.from(m[1].split(',')[1], 'base64');
}

// SVG logos (currentColor — theme-adaptive)
writeFileSync(resolve(OUT, 'logo-mark.svg'), grabTemplate('LOGO_MARK'));
writeFileSync(resolve(OUT, 'logo-full.svg'), grabTemplate('LOGO_FULL'));

// base64 JPEGs
writeFileSync(resolve(OUT, 'bg-copper.jpg'), grabDataUrl('IMG_COPPER'));
writeFileSync(resolve(OUT, 'motor-light.jpg'), grabDataUrl('IMG_MOTOR'));
writeFileSync(resolve(OUT, 'motor-dark.jpg'), grabDataUrl('IMG_MOTOR_D'));

// file-based images
copyFileSync(resolve(PORTAL, 'src/assets/cover.png'), resolve(OUT, 'cover.png'));
copyFileSync(resolve(PORTAL, 'public/favicon.svg'), resolve(OUT, 'favicon.svg'));
copyFileSync(resolve(PORTAL, 'public/icons.svg'), resolve(OUT, 'icons.svg'));

console.log('Extracted 8 brand assets to', OUT);
```

- [ ] **Step 2: Run the extractor**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
cd "$DS"
node scripts/extract-images.mjs
```
Expected: `Extracted 8 brand assets to …\images`.

- [ ] **Step 3: Verify all 8 files exist with valid magic bytes**

```bash
node -e '
const fs=require("fs"); const p=require("path");
const dir=p.resolve("plugins/ar-theme/skills/ar-theme/assets/images");
const svg=["logo-mark.svg","logo-full.svg","favicon.svg","icons.svg"];
const jpg=["bg-copper.jpg","motor-light.jpg","motor-dark.jpg"];
const png=["cover.png"];
let ok=true;
for(const f of svg){const s=fs.readFileSync(p.join(dir,f),"utf8"); if(!s.includes("<svg")){console.error("BAD SVG",f);ok=false;}}
for(const f of jpg){const b=fs.readFileSync(p.join(dir,f)); if(!(b[0]===0xFF&&b[1]===0xD8)){console.error("BAD JPEG",f);ok=false;} if(b.length<1000){console.error("TINY",f);ok=false;}}
for(const f of png){const b=fs.readFileSync(p.join(dir,f)); if(!(b[0]===0x89&&b[1]===0x50)){console.error("BAD PNG",f);ok=false;}}
console.log(ok?"images OK — 8/8 valid":"images FAILED"); process.exit(ok?0:1);
'
```
Expected: `images OK — 8/8 valid`.

- [ ] **Step 4: Write the images README**

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/images/README.md`:
```markdown
# AR brand images

| File | Origin (portal) | Use |
|------|-----------------|-----|
| `logo-mark.svg` | `LOGO_MARK` | Square brand mark. `currentColor` — set CSS `color` to theme it. |
| `logo-full.svg` | `LOGO_FULL` | Full wordmark logo. `currentColor`. |
| `cover.png` | `src/assets/cover.png` | Landing hero cover (motor on backdrop). |
| `bg-copper.jpg` | `IMG_COPPER` | Copper texture — section/hero backdrop. |
| `motor-light.jpg` | `IMG_MOTOR` | Motor photo, light contexts. |
| `motor-dark.jpg` | `IMG_MOTOR_D` | Motor photo, dark contexts. |
| `favicon.svg` | `public/favicon.svg` | Browser favicon. |
| `icons.svg` | `public/icons.svg` | Icon sprite. |

Regenerate with `node scripts/extract-images.mjs` from the repo root.
```

- [ ] **Step 5: Commit**

```bash
cd "$DS"
git add scripts/extract-images.mjs plugins/ar-theme/skills/ar-theme/assets/images
git commit -m "feat(images): extract + bundle portal brand assets (logos, cover, motor, copper, favicons)"
```

---

### Task 4: Core layout patterns (sidebar, header, card grid)

**Files:**
- Create: `assets/patterns/sidebar-shell.html`
- Create: `assets/patterns/page-header.html`
- Create: `assets/patterns/card-grid.html`

**Consumes:** classes from T2 (`.sidebar`, `.navbtn`/`.navbtn.active`, `.glass`, `.h-display`, `.btn`, `.tag`, `.font-mono`). Each file is a standalone preview: links `../ar-theme.css`, sets `.ar-bg-light`/`.ar-bg-dark` on `<body>`, and carries a one-line comment on JSX adaptation.

- [ ] **Step 1: Write `sidebar-shell.html`**

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/patterns/sidebar-shell.html`:
```html
<!-- AR pattern: dark sidebar shell. JSX: replace class= with className=, map nav items to {items.map(...)}, toggle .active by route. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Sidebar shell</title><link rel="stylesheet" href="../ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0">
  <div style="display:flex; min-height:100vh">
    <aside class="sidebar" style="width:240px; flex-shrink:0; padding:20px 14px; display:flex; flex-direction:column; gap:6px">
      <div class="logo-mark" style="width:40px; height:40px; color:#E2965A; margin:6px 8px 18px"><!-- inline logo-mark.svg here --></div>
      <button class="navbtn active">Command Deck</button>
      <button class="navbtn">Agenda</button>
      <button class="navbtn">Live Meeting</button>
      <button class="navbtn">Actions</button>
      <button class="navbtn">Decisions</button>
      <div style="flex:1"></div>
      <button class="navbtn">Settings</button>
    </aside>
    <main style="flex:1; padding:32px">
      <h1 class="h-display" style="font-size:34px; margin:0 0 8px">Main content</h1>
      <p class="text-dim">Sidebar stays dark in both themes by design.</p>
    </main>
  </div>
</body></html>
```

- [ ] **Step 2: Write `page-header.html`**

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/patterns/page-header.html`:
```html
<!-- AR pattern: command-deck page header (title + eyebrow + actions + tags). JSX: class=→className=. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Page header</title><link rel="stylesheet" href="../ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0; padding:32px">
  <header style="display:flex; align-items:flex-end; justify-content:space-between; gap:16px; flex-wrap:wrap; margin-bottom:24px">
    <div>
      <div class="grad-copper font-mono" style="font-size:12px; letter-spacing:0.16em; text-transform:uppercase; margin-bottom:8px">Steering Committee</div>
      <h1 class="h-display" style="font-size:40px; margin:0">Command Deck</h1>
      <p class="text-dim" style="margin:6px 0 0">Monday governance, machined to tolerance.</p>
    </div>
    <div style="display:flex; gap:10px; align-items:center">
      <span class="tag tag-green">ON TRACK</span>
      <button class="btn">Export</button>
      <button class="btn btn-copper-live" style="color:#fff">New agenda item</button>
    </div>
  </header>
  <div class="glass" style="padding:24px">Page body…</div>
</body></html>
```

- [ ] **Step 3: Write `card-grid.html`**

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/patterns/card-grid.html`:
```html
<!-- AR pattern: responsive glass card grid. JSX: class=→className=, map cards. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Card grid</title><link rel="stylesheet" href="../ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0; padding:32px">
  <div style="display:grid; grid-template-columns:repeat(auto-fill,minmax(260px,1fr)); gap:18px">
    <div class="glass row-fade" style="padding:22px">
      <div class="tag tag-copper" style="margin-bottom:10px">METRIC</div>
      <div class="font-mono" style="font-size:34px; font-weight:600">92%</div>
      <div class="text-dim" style="margin-top:4px">On-time decisions</div>
    </div>
    <div class="glass row-fade" style="padding:22px">
      <div class="tag tag-amber" style="margin-bottom:10px">RAG</div>
      <div class="font-mono" style="font-size:34px; font-weight:600">3</div>
      <div class="text-dim" style="margin-top:4px">Amber items</div>
    </div>
    <div class="glass row-fade" style="padding:22px">
      <div class="tag tag-red" style="margin-bottom:10px">OVERDUE</div>
      <div class="font-mono" style="font-size:34px; font-weight:600">1</div>
      <div class="text-dim" style="margin-top:4px">Delayed action</div>
    </div>
  </div>
</body></html>
```

- [ ] **Step 4: Verify the three files reference the theme and use no legacy names**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
node -e '
const fs=require("fs"),p=require("path");
const dir=p.resolve("plugins/ar-theme/skills/ar-theme/assets/patterns");
const files=["sidebar-shell.html","page-header.html","card-grid.html"];
const banned=["btn-cyan","grad-anim","rowfade","navbtn on","scp-root"," side\""];
let ok=true;
for(const f of files){const s=fs.readFileSync(p.join(dir,f),"utf8");
  if(!s.includes("../ar-theme.css")){console.error("no theme link",f);ok=false;}
  for(const b of banned) if(s.includes(b)){console.error("legacy",b,"in",f);ok=false;}}
console.log(ok?"core patterns OK":"FAILED");process.exit(ok?0:1);
'
```
Expected: `core patterns OK`. Then open each file in a browser; confirm it renders (sidebar dark, glass cards, copper button).

- [ ] **Step 5: Commit**

```bash
cd "$DS"
git add plugins/ar-theme/skills/ar-theme/assets/patterns/sidebar-shell.html plugins/ar-theme/skills/ar-theme/assets/patterns/page-header.html plugins/ar-theme/skills/ar-theme/assets/patterns/card-grid.html
git commit -m "feat(patterns): sidebar shell, page header, card grid"
```

---

### Task 5: Homepage patterns (4 variants)

**Files:**
- Create: `assets/patterns/homepage/1-cinematic.html`
- Create: `assets/patterns/homepage/2-centered-hero.html`
- Create: `assets/patterns/homepage/3-split.html`
- Create: `assets/patterns/homepage/4-minimal.html`

**Consumes:** T2 classes (`.btn-copper-live`, `.grad-copper`, `.glass`, `.h-display`, `.ar-veil`, `.logo-mark`) and T3 images via relative path `../../images/…`. Variant 1 mirrors the portal's `Login` landing.

- [ ] **Step 1: Write `1-cinematic.html`** (portal's actual landing)

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/patterns/homepage/1-cinematic.html`:
```html
<!-- AR homepage variant 1: cinematic full-bleed (the SC Portal landing). JSX: class=→className=, swap <img> for imported asset. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Cinematic landing</title><link rel="stylesheet" href="../../ar-theme.css"></head>
<body style="margin:0; min-height:100vh; position:relative; overflow:hidden; background:#fff">
  <div style="position:absolute; left:-8%; bottom:-8%; width:96%; height:105%;
    background:url('../../images/cover.png') left bottom / contain no-repeat; z-index:0"></div>
  <header style="position:relative; z-index:3; display:flex; align-items:center; justify-content:space-between; padding:26px 48px">
    <div class="logo-mark" style="height:30px; color:#19191b"><!-- inline logo-full.svg --></div>
    <button class="btn btn-ghost" title="Toggle theme">☾</button>
  </header>
  <div class="row-fade" style="position:relative; z-index:3; padding:54px 56px 0; display:flex; flex-direction:column; align-items:flex-end; text-align:right">
    <div class="grad-copper font-mono" style="font-size:14px; font-weight:700; letter-spacing:0.16em; text-transform:uppercase; margin-bottom:18px">Steering Committee Portal</div>
    <h1 class="h-display" style="font-size:clamp(44px,6.5vw,94px); margin:0">Run with Precision.</h1>
    <p class="text-dim" style="font-size:clamp(13.5px,1vw,15.5px); line-height:1.55; margin:18px 0 0; max-width:430px">
      Agendas, approvals, actions and minutes — one disciplined workspace, machined to the same tolerances as our motors.</p>
    <button class="btn-copper-live" style="margin-top:36px; border-radius:12px; padding:15px 30px; font-size:16px; font-weight:700; color:#fff">Enter →</button>
    <div class="text-dim" style="margin-top:14px; font-size:13.5px">Authorized members only</div>
  </div>
</body></html>
```

- [ ] **Step 2: Write `2-centered-hero.html`**

Create `…/homepage/2-centered-hero.html`:
```html
<!-- AR homepage variant 2: centered hero over mesh gradient. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Centered hero</title><link rel="stylesheet" href="../../ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0; min-height:100vh; display:flex; flex-direction:column; align-items:center; justify-content:center; text-align:center; padding:24px">
  <div class="logo-mark" style="width:56px; height:56px; color:#E2965A; margin-bottom:22px"><!-- inline logo-mark.svg --></div>
  <div class="grad-copper font-mono" style="font-size:13px; font-weight:700; letter-spacing:0.16em; text-transform:uppercase; margin-bottom:14px">Abhinava Rizel</div>
  <h1 class="h-display" style="font-size:clamp(40px,6vw,80px); margin:0; max-width:14ch">Run with Precision.</h1>
  <p class="text-dim" style="font-size:16px; line-height:1.55; margin:18px 0 0; max-width:520px">One disciplined workspace for governance, machined to tolerance.</p>
  <button class="btn-copper-live" style="margin-top:34px; border-radius:12px; padding:15px 32px; font-size:16px; font-weight:700; color:#fff">Get started →</button>
</body></html>
```

- [ ] **Step 3: Write `3-split.html`**

Create `…/homepage/3-split.html`:
```html
<!-- AR homepage variant 3: split image / content. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Split</title><link rel="stylesheet" href="../../ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0; min-height:100vh">
  <div style="display:grid; grid-template-columns:1fr 1fr; min-height:100vh">
    <div class="banner" style="border-radius:0; min-height:100vh">
      <div class="bg" style="background-image:url('../../images/motor-light.jpg')"></div>
      <div class="ar-veil"></div>
      <div class="inner"><div class="logo-mark" style="height:28px; color:#fff"><!-- logo-full.svg --></div></div>
    </div>
    <div style="display:flex; flex-direction:column; justify-content:center; padding:8vw 6vw">
      <div class="grad-copper font-mono" style="font-size:13px; font-weight:700; letter-spacing:0.16em; text-transform:uppercase; margin-bottom:14px">Steering Committee</div>
      <h1 class="h-display" style="font-size:clamp(36px,4.5vw,64px); margin:0">Run with Precision.</h1>
      <p class="text-dim" style="font-size:15.5px; line-height:1.55; margin:18px 0 0; max-width:46ch">Agendas, approvals, actions and minutes in one place.</p>
      <button class="btn-copper-live" style="margin-top:30px; align-self:flex-start; border-radius:12px; padding:14px 28px; font-size:16px; font-weight:700; color:#fff">Enter →</button>
    </div>
  </div>
</body></html>
```

- [ ] **Step 4: Write `4-minimal.html`**

Create `…/homepage/4-minimal.html`:
```html
<!-- AR homepage variant 4: minimal, no photo. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR — Minimal</title><link rel="stylesheet" href="../../ar-theme.css"></head>
<body class="ar-bg-dark" style="margin:0; min-height:100vh; display:flex; flex-direction:column; align-items:flex-start; justify-content:center; padding:0 10vw">
  <div class="logo-mark" style="height:30px; color:#fff; margin-bottom:26px"><!-- logo-full.svg --></div>
  <h1 class="h-display" style="font-size:clamp(40px,6vw,86px); margin:0; color:#f5f5f7">Run with <span class="grad-copper">Precision.</span></h1>
  <p style="font-size:16px; line-height:1.55; margin:18px 0 0; max-width:48ch; color:rgba(255,255,255,0.6)">A disciplined governance workspace.</p>
  <button class="btn-copper-live" style="margin-top:34px; border-radius:12px; padding:15px 32px; font-size:16px; font-weight:700; color:#fff">Get started →</button>
</body></html>
```

- [ ] **Step 5: Verify all 4 reference theme + images and use no legacy names**

```bash
node -e '
const fs=require("fs"),p=require("path");
const dir=p.resolve("plugins/ar-theme/skills/ar-theme/assets/patterns/homepage");
const files=["1-cinematic.html","2-centered-hero.html","3-split.html","4-minimal.html"];
const banned=["btn-cyan","grad-anim","rowfade","scp-root"];
let ok=true;
for(const f of files){const s=fs.readFileSync(p.join(dir,f),"utf8");
  if(!s.includes("../../ar-theme.css")){console.error("no theme link",f);ok=false;}
  for(const b of banned) if(s.includes(b)){console.error("legacy",b,"in",f);ok=false;}}
console.log(ok?"homepage variants OK (4/4)":"FAILED");process.exit(ok?0:1);
'
```
Expected: `homepage variants OK (4/4)`. Open all four in a browser (light + dark via `.ar-bg-*`/`dark` class); confirm copper CTA animates and images load.

- [ ] **Step 6: Commit**

```bash
cd "$DS"
git add plugins/ar-theme/skills/ar-theme/assets/patterns/homepage
git commit -m "feat(patterns): 4 homepage variants (cinematic, centered, split, minimal)"
```

---

### Task 6: Visual reference page

Replace the old standalone reference with one showing **every** component (incl. the superset additions) in **both themes**, plus image thumbnails and homepage links.

**Files:**
- Create: `assets/ar-design-reference.html` (supersedes the repo-root `ar-design-reference.html`, which is removed in T8)

**Consumes:** all T2 classes, T3 images (`images/…`), T5 homepage files (`patterns/homepage/…`).

- [ ] **Step 1: Write the reference page**

Create `ar-design-system/plugins/ar-theme/skills/ar-theme/assets/ar-design-reference.html`. It must:
- `<link rel="stylesheet" href="./ar-theme.css">`.
- Include a fixed top-right button that toggles `document.documentElement.classList.toggle('dark')` AND swaps `body` between `ar-bg-light`/`ar-bg-dark`, so a reviewer sees both themes.
- Render labelled sections, each containing live examples: **Buttons** (`.btn`, `.btn-copper`, `.btn-copper-live`, `.btn-red`, `.btn-green`, `.btn-ghost`); **Glass** (`.glass`, `.glass-hi`); **Tags** (all `.tag-*`); **Inputs** (`.inp`, `.inp.err`, `.lbl`); **Typography** (`.h-display`, `.grad-copper`, `.font-mono`, `.neon-*`); **Sidebar nav** (`.sidebar` + `.navbtn`/`.active`); **Banner** (`.banner` with `images/bg-copper.jpg` + `.ar-veil`); **Table** (`table.grid`); **Rubber stamps** (all `.stamp-*`); **Chips** (`.chipfile`); **Modal** (a static `.modalwrap` demo); **Animations** (`.pulse`, `.row-fade`, `.shake`).
- An **Images** section showing each file in `images/` as a thumbnail with its filename.
- A **Homepage variants** section linking to the four `patterns/homepage/*.html`.

```html
<!-- Skeleton; fill every section per Step 1. -->
<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>AR Copper Glass — reference</title><link rel="stylesheet" href="./ar-theme.css"></head>
<body class="ar-bg-light" style="margin:0; padding:40px 6vw">
  <button id="t" class="btn" style="position:fixed; top:18px; right:18px; z-index:200">Toggle theme</button>
  <h1 class="h-display" style="font-size:44px">AR Copper Glass <span class="grad-copper">Design System</span></h1>
  <!-- … sections: Buttons / Glass / Tags / Inputs / Typography / Sidebar / Banner / Table / Stamps / Chips / Modal / Animations / Images / Homepage … -->
  <script>
    document.getElementById('t').onclick=()=>{
      const d=document.documentElement.classList.toggle('dark');
      document.body.classList.toggle('ar-bg-dark',d);
      document.body.classList.toggle('ar-bg-light',!d);
    };
  </script>
</body></html>
```

- [ ] **Step 2: Verify the reference covers all superset components**

```bash
node -e '
const fs=require("fs"),p=require("path");
const f=p.resolve("plugins/ar-theme/skills/ar-theme/assets/ar-design-reference.html");
const s=fs.readFileSync(f,"utf8");
const need=["btn-copper-live","glass-hi","tag-green","inp","grad-copper","neon-c","navbtn","banner","table.grid","rubber-stamp","stamp-approved","chipfile","modalwrap","shake","images/","patterns/homepage/","classList.toggle(\x27dark\x27)"];
const miss=need.filter(n=>!s.includes(n));
console.log(miss.length?("MISSING "+miss):"reference OK — all sections present");process.exit(miss.length?1:0);
'
```
Expected: `reference OK — all sections present`. Open in a browser, click Toggle theme, confirm every section renders in light and dark and nothing visually regresses vs the portal.

- [ ] **Step 3: Commit**

```bash
cd "$DS"
git add plugins/ar-theme/skills/ar-theme/assets/ar-design-reference.html
git commit -m "feat(reference): full showcase incl. superset components + both themes + images + homepage links"
```

---

### Task 7: SKILL.md + dark-mode toggle helper

The self-contained skill that copies assets from **its own directory** and wires them into a target project.

**Files:**
- Create: `plugins/ar-theme/skills/ar-theme/SKILL.md`
- Create: `plugins/ar-theme/skills/ar-theme/assets/dark-mode-toggle.md`

**Consumes:** all assets under `assets/`.

- [ ] **Step 1: Write the dark-mode toggle helper**

Create `…/assets/dark-mode-toggle.md`:
```markdown
# Dark-mode toggle (drop-in)

Dark mode = the `dark` class on `<html>`. Light is the default.

## Minimal toggle
```js
document.documentElement.classList.toggle('dark')
```

## Button + persistence + system preference
```html
<button id="theme-toggle" class="btn btn-ghost" aria-label="Toggle theme">☾</button>
```
```js
const root = document.documentElement;
const saved = localStorage.getItem('theme');
if (saved === 'dark' || (!saved && matchMedia('(prefers-color-scheme: dark)').matches)) root.classList.add('dark');
document.getElementById('theme-toggle').onclick = () => {
  const dark = root.classList.toggle('dark');
  localStorage.setItem('theme', dark ? 'dark' : 'light');
};
```
Also switch the page background: `body.classList.toggle('ar-bg-dark', dark)` / `('ar-bg-light', !dark)`.
```

- [ ] **Step 2: Write `SKILL.md`**

Create `plugins/ar-theme/skills/ar-theme/SKILL.md`:
```markdown
---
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
```

- [ ] **Step 3: Verify the skill front-matter and self-contained references**

```bash
node -e '
const fs=require("fs"),p=require("path");
const f=p.resolve("plugins/ar-theme/skills/ar-theme/SKILL.md");
const s=fs.readFileSync(f,"utf8");
const fm=/^---\n[\s\S]*?\nname:\s*ar-theme[\s\S]*?\ndescription:[\s\S]*?\n---/.test(s);
const owndir=s.includes("own `assets/` folder")||s.includes("this skill\x27s own");
const noHardPath=!s.includes("C:\\\\Users");
console.log((fm&&owndir&&noHardPath)?"SKILL.md OK — valid front-matter, self-contained, no hardcoded path":"FAILED "+JSON.stringify({fm,owndir,noHardPath}));
process.exit((fm&&owndir&&noHardPath)?0:1);
'
```
Expected: `SKILL.md OK — …`.

- [ ] **Step 4: Commit**

```bash
cd "$DS"
git add plugins/ar-theme/skills/ar-theme/SKILL.md plugins/ar-theme/skills/ar-theme/assets/dark-mode-toggle.md
git commit -m "feat(skill): self-contained ar-theme SKILL.md + dark-mode toggle helper"
```

---

### Task 8: README + CHANGELOG + release-zip script; remove superseded root files

**Files:**
- Create: `ar-design-system/README.md` (overwrites the old one)
- Create: `ar-design-system/CHANGELOG.md`
- Create: `ar-design-system/scripts/make-release-zip.ps1`
- Delete: `ar-design-system/ar-theme.css`, `ar-design-system/ar-design-reference.html` (superseded — now inside the plugin)

- [ ] **Step 1: Write the release-zip script (PowerShell — Windows-native, no deps)**

Create `ar-design-system/scripts/make-release-zip.ps1`:
```powershell
# Build a distributable zip of the ar-theme plugin (for non-git coworkers).
# Run from repo root:  powershell -ExecutionPolicy Bypass -File scripts/make-release-zip.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$plugin = Join-Path $root 'plugins/ar-theme'
$version = (Get-Content (Join-Path $plugin '.claude-plugin/plugin.json') | ConvertFrom-Json).version
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$zip = Join-Path $dist "ar-theme-v$version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $plugin -DestinationPath $zip
Write-Host "Wrote $zip"
# Non-Windows alternative:  (cd plugins && zip -r ../dist/ar-theme-v<version>.zip ar-theme)
```

- [ ] **Step 2: Write `CHANGELOG.md`**

Create `ar-design-system/CHANGELOG.md`:
```markdown
# Changelog

## 1.0.0 — 2026-06-25
- Initial release. Copper Glass theme as a faithful superset of the SC Portal's live CSS
  (glass, copper buttons incl. animated `.btn-copper-live`, tags, inputs, sidebar nav,
  rubber-stamp badges, hero banner, `table.grid`, modal, shake, neon, chips) — light + dark.
- Bundled brand images: logos, cover, motor (light/dark), copper texture, favicons.
- Layout patterns: sidebar shell, page header, card grid, and 4 homepage variants.
- Self-contained `ar-theme` skill + dark-mode toggle helper.
- Visual reference page showing every component in both themes.
```

- [ ] **Step 3: Write `README.md`**

Create `ar-design-system/README.md`:
```markdown
# AR Design System — Copper Glass

Shareable Claude Code plugin for the Abhinava Rizel Copper Glass theme. One source of
truth, manually versioned. Same UI/UX as the SC Portal.

## Install (Claude Code / Cowork)
```
/plugin marketplace add BVNMadhu/ar-design-system
/plugin install ar-theme
```
Then in any project: ask Claude to "apply the AR theme" (or scaffold an AR homepage/sidebar).

## Install without git
Download `ar-theme-vX.Y.Z.zip` from the latest GitHub release, unzip, and drop the
`ar-theme/` folder into your local Claude plugins/skills directory.

## What's inside
- `plugins/ar-theme/skills/ar-theme/assets/ar-theme.css` — the theme (light + dark).
- `…/assets/images/` — brand images.  `…/assets/patterns/` — sidebar / header / cards / 4 homepages.
- `…/assets/ar-design-reference.html` — open in a browser to see everything.

## Key classes
`.glass` `.glass-hi` · `.btn` `.btn-copper` `.btn-copper-live` `.btn-red` `.btn-green` ·
`.tag` (+ `-copper/amber/green/red/blue/violet/dim`) · `.inp` `.lbl` · `.navbtn` `.navbtn.active` `.sidebar` ·
`.ar-bg-light` `.ar-bg-dark` `.ar-veil` `.banner` · `table.grid` · `.modalwrap` ·
`.rubber-stamp` + `.stamp-approved/rejected/pending/escalated/info` · `.chipfile` ·
`.grad-copper` `.h-display` `.font-mono` `.neon-c/r/a/g/m` · `.pulse` `.row-fade` `.shake`

Dark mode: add the `dark` class to `<html>`.

## Updating (maintainer)
1. Edit assets. 2. Bump `plugins/ar-theme/.claude-plugin/plugin.json` version + `CHANGELOG.md`.
3. `git commit` + `git tag vX.Y.Z` + `git push --tags`. 4. Create a GitHub release.
5. `powershell -ExecutionPolicy Bypass -File scripts/make-release-zip.ps1` and attach `dist/ar-theme-vX.Y.Z.zip`.
6. Tell coworkers to run `/plugin update ar-theme` (or grab the new zip). Nothing auto-updates.

> If you previously used the personal `~/.claude/skills/ar-theme/` skill, delete it after
> installing this plugin to avoid a duplicate `ar-theme` skill.
```

- [ ] **Step 4: Remove superseded root files and build the zip**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
cd "$DS"
git rm ar-theme.css ar-design-reference.html
powershell -ExecutionPolicy Bypass -File scripts/make-release-zip.ps1
```
Expected: `Wrote …\dist\ar-theme-v1.0.0.zip`.

- [ ] **Step 5: Verify the zip contains the plugin**

```bash
node -e '
const {execSync}=require("child_process");
const out=execSync("powershell -NoProfile -Command \"Add-Type -A System.IO.Compression.FileSystem; [IO.Compression.ZipFile]::OpenRead((Resolve-Path dist/ar-theme-v1.0.0.zip)).Entries.FullName\"").toString();
const need=["ar-theme/.claude-plugin/plugin.json","ar-theme/skills/ar-theme/SKILL.md","ar-theme/skills/ar-theme/assets/ar-theme.css"];
const miss=need.filter(n=>!out.replace(/\\\\/g,"/").includes(n));
console.log(miss.length?("MISSING IN ZIP "+miss):"zip OK — plugin contents present");process.exit(miss.length?1:0);
'
```
Expected: `zip OK — plugin contents present`.

- [ ] **Step 6: Commit**

```bash
cd "$DS"
git add -A
git commit -m "docs+release: README, CHANGELOG, make-release-zip.ps1; drop superseded root files"
```

---

### Task 9: End-to-end verification + retire the old personal skill

Prove the plugin installs and applies, then remove the hardcoded-path personal skill.

**Files:**
- Delete (after confirming the plugin works): `C:\Users\BVNMadhu\.claude\skills\ar-theme\` (the old personal skill).

- [ ] **Step 1: Add the local marketplace and install the plugin**

In an interactive Claude Code session (these are slash commands, not Bash):
```
/plugin marketplace add C:\Users\BVNMadhu\Documents\AR AI Projects\ar-design-system
/plugin install ar-theme@ar-design-system
```
Expected: marketplace adds without manifest errors; `ar-theme` installs; the `ar-theme` skill appears in the skills list. (If a name clash is reported with the old personal `ar-theme`, that confirms Step 4 is needed.)

- [ ] **Step 2: Apply the theme to a throwaway project**

```bash
SCRATCH="/c/Users/BVNMadhu/Documents/AR AI Projects/Test/ar-theme-smoke"
mkdir -p "$SCRATCH/src"
printf 'body{font-family:sans-serif}\n' > "$SCRATCH/src/index.css"
printf '<!doctype html><html><head><link rel="stylesheet" href="src/index.css"></head><body class="ar-bg-light"><button class="btn-copper-live" style="color:#fff;padding:14px 24px;border-radius:12px">Live copper</button><div class="glass" style="padding:24px;margin-top:20px">Glass</div></body></html>\n' > "$SCRATCH/index.html"
```
Then invoke the installed `ar-theme` skill against `$SCRATCH` (ask Claude to "apply the AR theme to this project").

- [ ] **Step 3: Confirm the apply result**

```bash
SCRATCH="/c/Users/BVNMadhu/Documents/AR AI Projects/Test/ar-theme-smoke"
test -f "$SCRATCH/src/ar-theme.css" && echo "css copied" || echo "MISSING css"
head -1 "$SCRATCH/src/index.css" | grep -q "@import './ar-theme.css';" && echo "import wired" || echo "MISSING import"
```
Expected: `css copied` and `import wired`. Open `$SCRATCH/index.html` in a browser: the copper button must animate and the glass panel must show the frosted blur — in both light and dark (toggle `dark` on `<html>`).

- [ ] **Step 4: Retire the old personal skill**

After Steps 1–3 pass:
```bash
rm -rf "/c/Users/BVNMadhu/.claude/skills/ar-theme"
echo "old personal ar-theme skill removed"
```

- [ ] **Step 5: Push the repo (maintainer action) — optional, when ready to share**

```bash
DS="/c/Users/BVNMadhu/Documents/AR AI Projects/ar-design-system"
cd "$DS"
# Create the PUBLIC repo and push (requires gh auth):
gh repo create BVNMadhu/ar-design-system --public --source=. --remote=origin --push
git tag v1.0.0
git push --tags
```
Expected: repo created, `master`/`main` + `v1.0.0` tag pushed. Coworkers can now `/plugin marketplace add BVNMadhu/ar-design-system`.

- [ ] **Step 6: Final commit (if any verification fixes were made)**

```bash
cd "$DS"
git add -A
git commit -m "test: end-to-end install + apply verified; retire old personal skill" --allow-empty
```

---

## Self-Review

**1. Spec coverage** (spec → task):
- §3 distribution architecture (repo = marketplace + plugin, zip) → T1 (manifests), T8 (zip), T9 (push). ✓
- §4 self-contained fix (copy from own dir) → T7 SKILL.md Step 2 + verify Step 3. ✓
- §5.1 theme superset (rubber-stamp, banner, table.grid, modal, shake, neon, chips; clean names; de-scope; light+dark) → T2. ✓
- §5.2 dark-mode toggle helper → T7 Step 1. ✓
- §5.3 brand images (SVG extract, base64 decode, copy cover/favicons, README) → T3. ✓
- §5.4 patterns + name rewrite (sidebar/header/cards + 4 homepages) → T4, T5. ✓
- §5.5 reference page (both themes, superset, image+homepage) → T6. ✓
- §6 skill behavior → T7 SKILL.md. ✓
- §7 versioning/update workflow → T8 README + CHANGELOG + zip script. ✓
- §8 migration (git init, restructure, retire old skill) → T1, T8 (root cleanup), T9 Step 4. ✓
- §9 dependencies (fonts via @import; no runtime coupling) → T2 base retains Google Fonts; consumer apps only `@import`. ✓
- §10 verification plan → T2/T3/T4/T5/T6/T7 checks + T9 E2E. ✓

**2. Placeholder scan:** No "TBD/TODO". The only fill-in-the-body item is T6 Step 1 (the reference page), which is fully specified by an explicit section list + a working skeleton + an automated coverage check in T6 Step 2 — the engineer cannot pass the check without filling every section. Acceptable. T4/T5 pattern files contain `<!-- inline logo here -->` comments — these are intentional placement markers, not unfinished code; the patterns render without them.

**3. Type/name consistency:** Class names are consistent across T2 (produced) and T4/T5/T6/T7 (consumed): `.btn-copper`, `.btn-copper-live`, `.navbtn.active`, `.sidebar`, `.grad-copper`, `.row-fade`, `table.grid`, `.rubber-stamp`, `.stamp-*`, `.banner`, `.chipfile`, `.modalwrap`. Image filenames consistent across T3 (produced) and T5/T6/T7 (consumed). Plugin/skill/marketplace names (`ar-theme`, `ar-design-system`, source `./plugins/ar-theme`) consistent across T1/T8/T9. Legacy names are banned by verification greps in T2/T4/T5. ✓
