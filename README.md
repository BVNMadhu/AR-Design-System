# AR Design System — Copper Glass

Shareable Claude Code plugin for the Abhinava Rizel Copper Glass theme. One source of
truth, manually versioned. Same UI/UX as the SC Portal.

## Install

After installing, **restart Claude Code** and ask: *"apply the AR theme"* in any project.

### Option A — Add the skill directly, one command (recommended; works in Cowork & everywhere)
Installs the skill into `~/.claude/skills/ar-theme/` — no git, no `/plugin` needed.

**Windows (PowerShell):**
```powershell
irm https://raw.githubusercontent.com/BVNMadhu/ar-design-system/master/scripts/install-skill.ps1 | iex
```
**macOS / Linux:**
```bash
curl -fsSL https://raw.githubusercontent.com/BVNMadhu/ar-design-system/master/scripts/install-skill.sh | bash
```
Pin a version by passing a tag, e.g. `... install-skill.ps1 v1.0.0`.

### Option B — As a plugin (interactive Claude Code **CLI** only)
`/plugin` works in the interactive `claude` terminal, **not** in Cowork/app windows.
```
/plugin marketplace add BVNMadhu/ar-design-system
/plugin install ar-theme@ar-design-system
```
This route supports `/plugin update ar-theme` for upgrades.

### Option C — Manual (no scripts)
Download `ar-theme-skill-vX.Y.Z.zip` from the latest [release](https://github.com/BVNMadhu/ar-design-system/releases),
unzip, and drop the `ar-theme/` folder into `~/.claude/skills/`. (The separate
`ar-theme-plugin-vX.Y.Z.zip` is for the plugin route in Option B.)

> Pick **one** route per machine — don't run both Option A/C and Option B, or you'll have two skills named `ar-theme`.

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

## Updating & rolling back (team members)

**Get the latest version:**
- Git: `/plugin marketplace update ar-design-system` then `/plugin update ar-theme`.
  (Or use the interactive `/plugin` menu; worst case `/plugin uninstall ar-theme` + `/plugin install ar-theme`.)
- No git: download the newest `ar-theme-vX.Y.Z.zip` from the GitHub release and replace your `ar-theme/` folder, then restart Claude Code.
- Updating the plugin only changes what gets copied into **new** work. To pull the new look into an app you already styled, ask Claude to **"re-apply the AR theme"** in that project.

**Stay on, or roll back to, an older theme — this is safe and easy:**
The theme is **copied** into each app (not linked), so a plugin update **never changes an app you've already built**.
- Keep the old look: do nothing — don't re-apply, and you can skip `/plugin update` entirely.
- Roll back an app after upgrading: restore the previous stylesheet —
  `git checkout <previous-commit> -- src/ar-theme.css`, or copy `ar-theme.css` out of an older
  release zip (e.g. `ar-theme-v1.0.0.zip`) back into the app.
- Different teammates can run different versions side by side — each app owns its own copy, so there's no central switch and nothing breaks underfoot.

> If you previously used the personal `~/.claude/skills/ar-theme/` skill, delete it after
> installing this plugin to avoid a duplicate `ar-theme` skill.
