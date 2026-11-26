# Build the Flutter app from an ASCII path.
# Gradle/Flutter tools break on non-ASCII project paths (shader compiler writes garbage paths),
# so we mirror the project to D:\xygo-flt-build and build there.
param(
    [switch]$Release
)

$ErrorActionPreference = 'Stop'
$src = (Join-Path (Get-Location) 'flt')
$dst = 'D:\xygo-flt-build'

if (-not (Test-Path $src)) { throw "flt folder not found: $src" }
if (-not (Test-Path $dst)) { New-Item -ItemType Directory -Path $dst | Out-Null }

robocopy $src $dst /MIR /XD build .dart_tool .gradle /NFL /NDL /NJH /NJS /NP | Out-Null

Push-Location $dst
try {
    flutter pub get
    if ($Release) {
        flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
    } else {
        flutter build apk --debug
    }
} finally {
    Pop-Location
}

$out = Join-Path $dst 'build\app\outputs\flutter-apk'
$target = Join-Path $src 'build\app\outputs\flutter-apk'
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item (Join-Path $out '*.apk') $target -Force
Write-Output "apk copied to: $target"
Get-ChildItem $target -Filter *.apk | Select-Object Name, Length
