# Build the web frontend.
# esbuild crashes with "Access is denied" when removing temp files from the
# system temp folder (sandbox / antivirus lock). Pointing TEMP at a folder
# inside the repo fixes it.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$web = Join-Path $root 'web'
$tmp = Join-Path $web '.tmp'

New-Item -ItemType Directory -Path $tmp -Force | Out-Null
$env:TEMP = $tmp
$env:TMP = $tmp

Push-Location $web
try {
    pnpm build
    if ($LASTEXITCODE -ne 0) { throw "pnpm build failed with exit code $LASTEXITCODE" }
} finally {
    Pop-Location
}

$out = Join-Path $root 'deploy\web'
if (-not (Test-Path $out)) { throw "output folder not found: $out" }
$files = Get-ChildItem $out -Recurse -File
$size = [math]::Round(($files | Measure-Object Length -Sum).Sum / 1MB, 1)
Write-Output ""
Write-Output "Build done: $out ($($files.Count) files, $size MB)"
Write-Output "index.html: $((Get-Item (Join-Path $out 'index.html')).LastWriteTime)"
