# Technitium

## Settings

`backup.zip.age` is an encrypted settings backup. Decrypt this archive, submit it in Dashboard > Settings > General > Restore Settings, then delete the decrypted copy.

```powershell
chezmoi decrypt "$HOME\.local\share\chezmoi\misc\technitium\backup.zip.age" --output "$HOME\Downloads\technitium-backup.zip"
```

## Watchdog

`technitium-watchdog.ps1` starts the Technitium DNS service (`DnsService`) when it isn't running. A scheduled task runs it as SYSTEM every 5 minutes.

The task runs a copy in `Program Files`, which only admins can write. This repo and every folder above it are writable by the user, so a task running the repo copy would let any user process run code as SYSTEM.

To install the script and create the task, or to replace an existing one, run this in an admin PowerShell:

```powershell
& "$HOME\.local\share\chezmoi\misc\technitium\install-watchdog.ps1"
```

Run it again after changing the watchdog script.

Check that it runs: `LastTaskResult` of `0` means the last run succeeded.

```powershell
Start-ScheduledTask 'Technitium Watchdog'
Get-ScheduledTaskInfo 'Technitium Watchdog'
```
