param([Parameter(Mandatory)][string]$Commit)

# The selected commit is included. A root commit has no parent, so use --root
git rev-parse --verify --quiet "$Commit^" *> $null
$base = if ($LASTEXITCODE -eq 0) { "$Commit^" } else { '--root' }

git -c advice.waitingForEditor=false rebase -i $base
$failed = $LASTEXITCODE -ne 0
# An edit stop exits with 0 but leaves the rebase in progress
$inProgress = Test-Path (Join-Path (git rev-parse --git-dir) 'rebase-merge')
if ($failed -or $inProgress) {
    Write-Host "`nRebase did not finish cleanly (conflict, edit stop, or dirty tree)."
    Read-Host 'Press Enter to close'
}
