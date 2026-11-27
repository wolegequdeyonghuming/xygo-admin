@echo off
setlocal enabledelayedexpansion

rem ============================================================
rem  Build script for Xygo Mobile (Flutter Android APK)
rem  Usage : build-flt.bat [release|debug]   (default: release)
rem  The repo path contains non-ASCII chars, which breaks the
rem  Flutter shader compiler. This script mirrors the project
rem  to D:\xygo-flt-build (pure ASCII), builds there, and
rem  copies the APKs back into the repo.
rem ============================================================

set "SRC=%~dp0..\flt"
set "DST=D:\xygo-flt-build"
set "MODE=%~1"
if "%MODE%"=="" set "MODE=release"

if not exist "%SRC%" (
  echo [ERROR] flt folder not found: %SRC%
  exit /b 1
)

echo [INFO] mode: %MODE%
echo [INFO] source: %SRC%
echo [INFO] build dir: %DST%

rem --- 1. mirror project to ascii path ---
if not exist "%DST%" mkdir "%DST%"
echo [STEP 1] syncing project to %DST% ...
robocopy "%SRC%" "%DST%" /MIR /XD build .dart_tool .gradle /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 (
  echo [ERROR] sync failed
  exit /b 1
)

rem --- 2. pub get ---
pushd "%DST%"
echo [STEP 2] flutter pub get ...
call flutter pub get
if errorlevel 1 (
  echo [ERROR] pub get failed
  popd
  exit /b 1
)

rem --- 3. build ---
if /I "%MODE%"=="debug" (
  echo [STEP 3] flutter build apk --debug ...
  call flutter build apk --debug
) else (
  echo [STEP 3] flutter build apk --release --split-per-abi --obfuscate ...
  call flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build\symbols
)
if errorlevel 1 (
  echo [ERROR] build failed
  popd
  exit /b 1
)
popd

rem --- 4. copy artifacts back ---
set "OUT=%DST%\build\app\outputs\flutter-apk"
set "TARGET=%SRC%\build\app\outputs\flutter-apk"
if not exist "%TARGET%" mkdir "%TARGET%"
echo [STEP 4] copying apk to %TARGET% ...
copy /Y "%OUT%\*.apk" "%TARGET%" >nul
if errorlevel 1 (
  echo [ERROR] copy failed
  exit /b 1
)

echo.
echo ============================================================
echo  Build done!
echo  Output: %TARGET%
echo ============================================================
dir /b "%TARGET%\*.apk"

endlocal
