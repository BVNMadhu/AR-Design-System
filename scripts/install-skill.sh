#!/usr/bin/env bash
# Installs the AR Theme skill directly into ~/.claude/skills/ar-theme  (no git, no /plugin needed).
#
# One-liner (recommended):
#   curl -fsSL https://raw.githubusercontent.com/BVNMadhu/ar-design-system/master/scripts/install-skill.sh | bash
#
# Or run a pinned version:
#   bash scripts/install-skill.sh v1.0.0
#
# [ref] (optional) = a release tag (e.g. v1.0.0) or branch. Defaults to master (latest).
set -euo pipefail
repo="BVNMadhu/ar-design-system"
ref="${1:-master}"
dest="$HOME/.claude/skills/ar-theme"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $repo@$ref ..."
curl -fsSL "https://codeload.github.com/$repo/tar.gz/$ref" | tar -xz -C "$tmp"

# The skill folder is the one named 'ar-theme' that contains SKILL.md directly.
skill="$(find "$tmp" -type d -name ar-theme -exec test -f '{}/SKILL.md' ';' -print | head -n1)"
[ -n "$skill" ] || { echo "Could not find the ar-theme skill folder in the download." >&2; exit 1; }

rm -rf "$dest"
mkdir -p "$(dirname "$dest")"
cp -R "$skill" "$dest"
echo ""
echo "AR Theme skill installed to $dest"
echo "Restart Claude Code, then ask: 'apply the AR theme'."
