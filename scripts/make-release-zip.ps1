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
