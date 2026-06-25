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
