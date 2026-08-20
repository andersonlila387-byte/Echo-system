# Start Echo lab (Evilginx2 engine, Echo branding). AUTHORIZED USE ONLY.
#
# Default: NEW Windows Terminal tab + developer mode (self-signed certs for local lab).
# Same tab:     .\start-echo.ps1 -Here
# Production:   .\start-echo.ps1 -Public     (real domain + Let's Encrypt; no -developer)
# Rebuild:      .\start-echo.ps1 -Rebuild
#
# Local DNS: after setting phishlet hostname, run as Admin:
#   .\add-local-hosts.ps1
# or:  phishlets get-hosts <name>  then copy lines into hosts file.

param(
  [switch]$Here,       # run in this terminal instead of a new tab
  [switch]$Rebuild,
  [switch]$Public      # real domain / autocert (disables -developer)
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Eg   = Join-Path $Root 'evilginx2'
$Exe  = Join-Path $Eg 'build\evilginx.exe'
$Phishlets = Join-Path $Eg 'phishlets'
$GoTmp = Join-Path $Eg '.gotmp'
$GoCache = Join-Path $Eg '.gocache'

# Local lab default: self-signed certs (skip Let's Encrypt / public domain)
$Developer = -not $Public
if ($env:ECHO_PUBLIC -eq '1') { $Developer = $false }
if ($env:ECHO_DEVELOPER -eq '0') { $Developer = $false }
if ($env:ECHO_DEVELOPER -eq '1') { $Developer = $true }

if ($Rebuild) { $env:ECHO_REBUILD = '1' }

if (-not (Test-Path (Join-Path $Eg 'main.go'))) {
  throw "evilginx2 folder missing: $Eg"
}

New-Item -ItemType Directory -Force -Path (Join-Path $Eg 'build'), $GoTmp, $GoCache | Out-Null

$env:GOTMPDIR = $GoTmp
$env:GOCACHE  = $GoCache
$env:TMP      = $GoTmp
$env:TEMP     = $GoTmp

function Build-Echo {
  Write-Host 'Building Echo (evilginx.exe) ...' -ForegroundColor Yellow
  $go = Get-Command go -ErrorAction SilentlyContinue
  if (-not $go) { throw 'Go is not on PATH. Install Go from https://go.dev/dl/' }

  Push-Location $Eg
  try {
    & go build -o '.\build\evilginx.exe' -mod=vendor 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Exe)) {
      Write-Host 'Build blocked (Windows Defender). Run as Admin: .\add-defender-exclusion.ps1' -ForegroundColor Red
      throw 'go build failed'
    }
  } finally {
    Pop-Location
  }
  Write-Host 'Build OK.' -ForegroundColor Green
}

if ($env:ECHO_REBUILD -eq '1' -or -not (Test-Path $Exe)) {
  if (Test-Path $Exe) { Remove-Item -Force $Exe -ErrorAction SilentlyContinue }
  Build-Echo
}

if (-not (Test-Path $Exe)) { throw "Echo binary missing: $Exe" }

# Port 443 must not be Apache/XAMPP — otherwise lure URLs show blank/not found
function Assert-PortFreeForEcho {
  $busy = @()
  foreach ($port in 443, 80) {
    $conns = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
    foreach ($c in $conns) {
      $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
      $name = if ($proc) { $proc.ProcessName } else { '?' }
      if ($name -match 'httpd|apache|nginx') {
        $busy += "port $port is used by $name (PID $($c.OwningProcess))"
      }
    }
  }
  if ($busy.Count -gt 0) {
    Write-Host ''
    Write-Host 'BLOCKED: web server is using ports Echo needs:' -ForegroundColor Red
    $busy | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
    Write-Host ''
    Write-Host 'Fix: stop XAMPP Apache, then start Echo again.' -ForegroundColor Cyan
    Write-Host '  XAMPP Control Panel -> Apache -> Stop' -ForegroundColor White
    Write-Host '  or Admin PowerShell:  Get-Process httpd | Stop-Process -Force' -ForegroundColor White
    Write-Host ''
    throw 'Apache/httpd must be stopped before Echo (local lab)'
  }
}
Assert-PortFreeForEcho

$EchoArgs = @('-p', $Phishlets)
if ($Developer) {
  $EchoArgs += '-developer'
  Write-Host 'Mode: DEVELOPER (self-signed TLS — local lab)' -ForegroundColor Yellow
} else {
  Write-Host 'Mode: PUBLIC (Let''s Encrypt — needs real domain + open 80/443)' -ForegroundColor Cyan
}

function Start-EchoHere {
  Set-Location $Eg
  & $Exe @EchoArgs
}

function Find-WindowsTerminal {
  $cmd = Get-Command wt.exe -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  foreach ($p in @(
      "$env:LOCALAPPDATA\Microsoft\WindowsApps\wt.exe",
      "$env:ProgramFiles\Windows Terminal\wt.exe"
    )) {
    if (Test-Path $p) { return $p }
  }
  return $null
}

function Start-EchoNewTab {
  $argStr = ($EchoArgs | ForEach-Object {
      if ($_ -match '\s') { '"{0}"' -f $_ } else { $_ }
    }) -join ' '

  $wtPath = Find-WindowsTerminal
  if ($wtPath) {
    $inner = "chcp 65001 >nul & `"$Exe`" $argStr"
    $argList = @(
      '-M', '-w', '0', 'nt', '--title', 'Echo', '-d', $Eg,
      'cmd', '/k', $inner
    )
    try {
      Start-Process -FilePath $wtPath -ArgumentList $argList | Out-Null
    } catch {
      Start-Process -FilePath $wtPath -ArgumentList @(
        '-w', '0', 'nt', '--title', 'Echo', '-d', $Eg, 'cmd', '/k', $inner
      ) | Out-Null
    }
    Write-Host 'Echo opened in a new terminal tab.' -ForegroundColor Cyan
    Write-Host '  Local DNS: run as Admin  .\add-local-hosts.ps1' -ForegroundColor DarkGray
    Write-Host '  Same window: .\start-echo.ps1 -Here' -ForegroundColor DarkGray
    return
  }

  Start-Process -FilePath $Exe -ArgumentList $EchoArgs -WorkingDirectory $Eg -WindowStyle Maximized | Out-Null
  Write-Host 'Echo opened in a new window.' -ForegroundColor Cyan
}

if ($Here -or $env:ECHO_HERE -eq '1') {
  Start-EchoHere
} else {
  Start-EchoNewTab
}
