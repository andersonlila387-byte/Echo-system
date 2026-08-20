#Requires -RunAsAdministrator
# Run: Right-click -> Run with PowerShell (Admin)
# Then: .\start-evilginx.ps1

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Eg   = Join-Path $Root 'evilginx2'

$paths = @(
  $Root,
  $Eg,
  (Join-Path $Eg 'build'),
  (Join-Path $Eg '.gotmp'),
  (Join-Path $Eg '.gocache'),
  (Join-Path $env:LOCALAPPDATA 'go-build'),
  $env:TEMP
)

Write-Host "Adding Defender exclusions..." -ForegroundColor Cyan
foreach ($p in $paths) {
  if (-not $p) { continue }
  try {
    Add-MpPreference -ExclusionPath $p
    Write-Host "  [path] $p" -ForegroundColor Green
  } catch {
    Write-Host "  [fail] $p — $($_.Exception.Message)" -ForegroundColor Red
  }
}

foreach ($proc in @('go.exe', 'compile.exe', 'link.exe', 'asm.exe', 'evilginx.exe', 'a.out.exe')) {
  try {
    Add-MpPreference -ExclusionProcess $proc
    Write-Host "  [proc] $proc" -ForegroundColor Green
  } catch {
    Write-Host "  [fail] $proc — $($_.Exception.Message)" -ForegroundColor Red
  }
}

Write-Host ''
Write-Host 'Current exclusion paths:' -ForegroundColor Cyan
(Get-MpPreference).ExclusionPath

Write-Host ''
Write-Host 'If evilginx was quarantined: Windows Security -> Protection history -> Allow/Restore' -ForegroundColor Yellow
Write-Host 'Next:  cd C:\xampp\htdocs\Echo ; .\start-evilginx.ps1' -ForegroundColor Cyan
pause
