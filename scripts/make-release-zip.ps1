# Build distributable zips for the ar-theme plugin + skill.
# Run from repo root:  powershell -ExecutionPolicy Bypass -File scripts/make-release-zip.ps1
$ErrorActionPreference = 'Stop'
$root    = Split-Path -Parent $PSScriptRoot
$plugin  = Join-Path $root 'plugins/ar-theme'
$skill   = Join-Path $plugin 'skills/ar-theme'
$version = (Get-Content (Join-Path $plugin '.claude-plugin/plugin.json') | ConvertFrom-Json).version
$dist    = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null

# 1) Plugin zip — for the Claude Code CLI plugin/marketplace route.
#    Zip root: ar-theme/  (contains .claude-plugin/plugin.json + skills/)
$pluginZip = Join-Path $dist "ar-theme-plugin-v$version.zip"
if (Test-Path $pluginZip) { Remove-Item $pluginZip -Force }
Compress-Archive -Path $plugin -DestinationPath $pluginZip
Write-Host "Wrote $pluginZip"

# 2) Skill zip — drop straight into ~/.claude/skills/  (Cowork / non-CLI route).
#    Zip root: ar-theme/  (contains SKILL.md + assets/)
$skillZip = Join-Path $dist "ar-theme-skill-v$version.zip"
if (Test-Path $skillZip) { Remove-Item $skillZip -Force }
Compress-Archive -Path $skill -DestinationPath $skillZip
Write-Host "Wrote $skillZip"

# Non-Windows alternative:
#   (cd plugins && zip -r ../dist/ar-theme-plugin-v<version>.zip ar-theme)
#   (cd plugins/ar-theme/skills && zip -r ../../../dist/ar-theme-skill-v<version>.zip ar-theme)
