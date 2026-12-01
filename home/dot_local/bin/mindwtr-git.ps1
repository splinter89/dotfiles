$Repo = "$env:APPDATA\mindwtr"
$Dir = "$env:LOCALAPPDATA\Mindwtr"

function Backup {
    git -C $Repo add -A
    if ($LASTEXITCODE) { return }
    git -C $Repo diff --cached --quiet
    if ($LASTEXITCODE) {
        git -C $Repo commit -q -m ("tasks backup: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss"))
    }
}

Backup
Start-Process "$Dir\mindwtr.exe" -WorkingDirectory $Dir
Wait-Process -Name mindwtr -ErrorAction SilentlyContinue
Start-Sleep 3
Backup
git -C $Repo push -q origin main
