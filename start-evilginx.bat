@echo off
setlocal
cd /d "%~dp0"

REM Force Go build artifacts into the project folder (for Defender exclusions)
set "GOTMPDIR=%~dp0evilginx2\.gotmp"
set "GOCACHE=%~dp0evilginx2\.gocache"
set "TMP=%GOTMPDIR%"
set "TEMP=%GOTMPDIR%"
if not exist "%GOTMPDIR%" mkdir "%GOTMPDIR%"
if not exist "%GOCACHE%" mkdir "%GOCACHE%"

REM Opens Echo in a NEW Windows Terminal tab (or new window)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-evilginx.ps1"
if errorlevel 1 (
  echo.
  echo If build was blocked by Defender:
  echo   1. Right-click add-defender-exclusion.ps1 - Run with PowerShell as Administrator
  echo   2. Run this bat again
  pause
)
endlocal
