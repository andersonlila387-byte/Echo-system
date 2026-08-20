# Start Echo (local lab defaults: new tab + developer mode)
param(
  [switch]$Here,
  [switch]$Rebuild,
  [switch]$Public
)
& "$PSScriptRoot\start-evilginx.ps1" -Here:$Here -Rebuild:$Rebuild -Public:$Public
