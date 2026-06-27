# Installs the AR Theme skill directly into ~/.claude/skills/ar-theme  (no git, no /plugin needed).
#
# One-liner (recommended):
#   irm https://raw.githubusercontent.com/BVNMadhu/ar-design-system/master/scripts/install-skill.ps1 | iex
#
# Or run a pinned version:
#   powershell -ExecutionPolicy Bypass -File scripts/install-skill.ps1 v1.0.0
#
# [ref] (optional) = a release tag (e.g. v1.0.0) or branch. Defaults to master (latest).
# Uses only built-in PowerShell (Invoke-WebRequest + Expand-Archive) — no tar/git dependency.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$repo = 'BVNMadhu/ar-design-system'
$ref  = if ($args.Count -ge 1 -and $args[0]) { $args[0] } else { 'master' }
$dest = Join-Path $HOME '.claude\skills\ar-theme'
$tmp  = Join-Path $env:TEMP ("ar-theme-install-" + [System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
  $url = "https://codeload.github.com/$repo/zip/$ref"
  Write-Host "Downloading $repo@$ref ..."
  $zip = Join-Path $tmp 'src.zip'
  Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
  Expand-Archive -Path $zip -DestinationPath $tmp -Force
  # The skill folder is the one named 'ar-theme' that contains SKILL.md directly
  # (the plugin folder is also named 'ar-theme' but holds .claude-plugin, not SKILL.md).
  $skill = Get-ChildItem -Path $tmp -Directory -Recurse |
           Where-Object { $_.Name -eq 'ar-theme' -and (Test-Path (Join-Path $_.FullName 'SKILL.md')) } |
           Select-Object -First 1
  if (-not $skill) { throw "Could not find the ar-theme skill folder in the download." }
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
  Copy-Item -Path $skill.FullName -Destination $dest -Recurse
  Write-Host ""
  Write-Host "AR Theme skill installed to $dest"
  Write-Host "Restart Claude Code, then ask: 'apply the AR theme'."
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
