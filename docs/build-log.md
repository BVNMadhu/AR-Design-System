# AR Theme Plugin — Build Log

Standalone record for the `ar-theme` Claude Code plugin. This repo is independent — it is
**not** part of the AR SC Portal project. (The theme's CSS was originally derived from the
SC Portal's UI as a one-time source; that provenance is documented in `design-spec.md`, but
there is no ongoing dependency.)

## What this is
A shareable, versioned Claude Code plugin that packages the **AR Copper Glass** design
system (theme CSS + brand images + layout patterns + a self-contained skill) so it can be
applied to any app and shared with coworkers. Repo doubles as a Claude plugin marketplace.
See `README.md` for install/usage, `design-spec.md` for the design, `implementation-plan.md`
for the task plan.

## Build summary (v1.0.0)
Built subagent-driven (fresh implementer + reviewer per task). 9 tasks, all reviewed clean.
Commits `b424a4e..ecc4301` (10 commits):

1. `b424a4e` — scaffold repo + plugin/marketplace manifests
2. `65f7092` — theme CSS as a faithful **superset** of the source portal's live CSS (de-scoped, clean public class names)
3. `620488a` — extract + bundle brand images (logos, cover, motor light/dark, copper, favicons)
4. `7c83a91` — core patterns: sidebar shell, page header, card grid
5. `375a0b4` — 4 homepage variants (cinematic, centered-hero, split, minimal)
6. `6d33859` — visual reference page (all components, both themes, image + homepage links)
7. `fe37855` + `294f8d6` — self-contained SKILL.md (copies from its own dir) + dark-mode toggle helper
8. `bace9c0` — README, CHANGELOG, PowerShell release-zip script; drop superseded root files
9. `ecc4301` — final-review polish (mkdirSync guard in extract-images + `.scale-in` reduced-motion parity)

## Final review
Whole-branch review (most-capable model): **Ready to ship — yes.** No Critical/Important
findings. Verified: theme is a faithful 1:1 superset of the source CSS (rubber-stamps,
banner, `table.grid`, modal, shake, neon, chips all present); referential integrity across
all 27 files (every class defined, every image bundled, relative paths correct at all
depths); manifests resolve; SKILL.md fully self-contained (zero hardcoded paths).

## Remaining steps (maintainer — not yet done)
1. **Publish (public):** `gh repo create BVNMadhu/ar-design-system --public --source=. --remote=origin --push` (or create the repo on github.com, then `git remote add origin … && git push -u origin master`). Then `git tag v1.0.0 && git push --tags`.
2. **Smoke-test the install** in an interactive Claude Code / Cowork session:
   `/plugin marketplace add BVNMadhu/ar-design-system` → `/plugin install ar-theme` → ask Claude to "apply the AR theme" to a scratch project and confirm it renders.
3. **Retire the old personal skill:** after confirming the plugin works, delete
   `~/.claude/skills/ar-theme/` (the old hardcoded-path version) to avoid a duplicate
   `ar-theme` skill name collision.
4. **Release zip (optional, for non-git coworkers):** `powershell -ExecutionPolicy Bypass -File scripts/make-release-zip.ps1` → attach `dist/ar-theme-v1.0.0.zip` to the GitHub release.

## Updating later (manual, versioned — nothing auto-updates)
Edit assets → bump `plugins/ar-theme/.claude-plugin/plugin.json` version + `CHANGELOG.md` →
commit + `git tag vX.Y.Z` + push → GitHub release → rebuild zip → tell coworkers to run
`/plugin update ar-theme` (or grab the new zip).
