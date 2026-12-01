#Requires -RunAsAdministrator
# Copies the watchdog into Program Files and creates or replaces its scheduled task
$ErrorActionPreference = 'Stop'

$dir = "$env:ProgramFiles\technitium-watchdog"
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item "$PSScriptRoot\technitium-watchdog.ps1" $dir -Force

$action = New-ScheduledTaskAction -Execute powershell -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$dir\technitium-watchdog.ps1`""
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5)
$principal = New-ScheduledTaskPrincipal -UserId SYSTEM -LogonType ServiceAccount
Register-ScheduledTask 'Technitium Watchdog' -Action $action -Trigger $trigger -Principal $principal -Force | Out-Null
