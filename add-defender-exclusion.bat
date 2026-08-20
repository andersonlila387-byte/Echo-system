@echo off
REM Run this ONCE as Administrator to allow building/running Evilginx in the lab.
net session >nul 2>&1
if errorlevel 1 (
  echo [!] Right-click this file -^> Run as administrator
  pause
  exit /b 1
)

set "ROOT=%~dp0"
set "EG=%ROOT%evilginx2"

echo Adding Defender exclusions for Echo lab...
powershell -NoProfile -Command ^
  "Add-MpPreference -ExclusionPath '%ROOT%';" ^
  "Add-MpPreference -ExclusionPath '%EG%';" ^
  "Add-MpPreference -ExclusionPath '%EG%\build';" ^
  "Add-MpPreference -ExclusionPath '%EG%\.gotmp';" ^
  "Add-MpPreference -ExclusionPath '%EG%\.gocache';" ^
  "Add-MpPreference -ExclusionProcess 'go.exe';" ^
  "Add-MpPreference -ExclusionProcess 'compile.exe';" ^
  "Add-MpPreference -ExclusionProcess 'link.exe';" ^
  "Add-MpPreference -ExclusionProcess 'evilginx.exe';" ^
  "Get-MpPreference | Select-Object -ExpandProperty ExclusionPath"

echo.
echo [OK] Exclusions added. Now run start-evilginx.bat
echo If a previous build was quarantined: Windows Security -^> Protection history -^> Restore
pause
