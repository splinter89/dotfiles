# Technitium

## Settings

`backup.zip` is a settings backup, stored encrypted in the dotfiles repo. Submit it in Dashboard > Settings > General > Restore Settings.

## Watchdog

`technitium-watchdog.ps1` starts the Technitium DNS service (`DnsService`) when it isn't running. A scheduled task runs it as SYSTEM every 5 minutes.

The task runs a copy in `Program Files`, which only admins can write. This folder and every folder above it are writable by the user, so a task running this copy would let any user process run code as SYSTEM.

To install the script and create the task, or to replace an existing one, run this in an admin PowerShell:

```powershell
& "$HOME\bunker\misc\technitium\install-watchdog.ps1"
```

Run it again after changing the watchdog script.

Check that it runs: `LastTaskResult` of `0` means the last run succeeded.

```powershell
Start-ScheduledTask 'Technitium Watchdog'
Get-ScheduledTaskInfo 'Technitium Watchdog'
```
