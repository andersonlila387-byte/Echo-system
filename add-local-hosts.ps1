# Add local hosts entries so Echo phishlet hostnames resolve to 127.0.0.1
# MUST run as Administrator.
#
# Usage:
#   .\add-local-hosts.ps1
#   .\add-local-hosts.ps1 -Hosts login.localhost,www.login.localhost,academy.login.localhost
#   .\add-local-hosts.ps1 -FromEcho   # common lab set for config domain localhost
#
# In Echo after setup:  phishlets get-hosts <name>
# then re-run this with those hostnames, or paste them into the hosts file manually.

param(
  [string[]]$Hosts = @(),
  [switch]$FromEcho
)

$ErrorActionPreference = 'Stop'
$hostsPath = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'

# Need admin to write hosts
$wid = [Security.Principal.WindowsIdentity]::GetCurrent()
$prin = New-Object Security.Principal.WindowsPrincipal($wid)
if (-not $prin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  Write-Host 'Re-launching as Administrator...' -ForegroundColor Yellow
  $arg = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
  if ($Hosts.Count -gt 0) {
    $joined = ($Hosts -join ',')
    $arg += " -Hosts `"$joined`""
  }
  if ($FromEcho) { $arg += ' -FromEcho' }
  Start-Process powershell -Verb RunAs -ArgumentList $arg | Out-Null
  exit 0
}

# Default local lab names (developer mode + config domain localhost)
if ($Hosts.Count -eq 0 -or $FromEcho) {
  $Hosts = @(
    'localhost',
    'login.localhost',
    'www.login.localhost',
    'academy.localhost',
    'academy.login.localhost',
    'www.academy.login.localhost',
    'assets.login.localhost'
  ) + $Hosts
}

# Expand comma-separated single string
$expanded = @()
foreach ($h in $Hosts) {
  foreach ($p in ($h -split ',')) {
    $p = $p.Trim().ToLower()
    if ($p) { $expanded += $p }
  }
}
$Hosts = $expanded | Select-Object -Unique

if (-not (Test-Path $hostsPath)) {
  throw "hosts file not found: $hostsPath"
}

$marker = '# Echo lab local phishlet hosts'
$content = Get-Content -Path $hostsPath -ErrorAction Stop
# drop previous Echo block
$newLines = @()
$skip = $false
foreach ($line in $content) {
  if ($line -eq $marker) { $skip = $true; continue }
  if ($skip) {
    if ($line -match '^\s*$' -or $line -match '^\s*#') {
      if ($line -eq $marker) { continue }
      # end block on blank after our entries? keep simple: skip 127.0.0.1 lines until blank after marker
      if ($line -match '^\s*127\.0\.0\.1\s+') { continue }
      $skip = $false
      if ($line -match '^\s*$') { continue }
    } elseif ($line -match '^\s*127\.0\.0\.1\s+') {
      continue
    } else {
      $skip = $false
    }
  }
  if (-not $skip) { $newLines += $line }
}

$block = @('', $marker)
foreach ($h in $Hosts) {
  $block += "127.0.0.1`t$h"
}
$block += ''

$out = ($newLines + $block) -join "`r`n"
Set-Content -Path $hostsPath -Value $out -Encoding ASCII -NoNewline
# ensure trailing newline
Add-Content -Path $hostsPath -Value '' -Encoding ASCII

Write-Host ''
Write-Host 'Updated hosts file:' -ForegroundColor Green
Write-Host "  $hostsPath"
Write-Host ''
Write-Host 'Added:' -ForegroundColor Cyan
foreach ($h in $Hosts) {
  Write-Host "  127.0.0.1  $h"
}
Write-Host ''
Write-Host 'Test:  ping login.localhost' -ForegroundColor Yellow
Write-Host 'In Echo: config domain localhost  then  phishlets get-hosts <name>' -ForegroundColor DarkGray
Write-Host 'Browser: use the lure URL from  lures get-url 0  (https://...)' -ForegroundColor DarkGray
Write-Host ''
pause
