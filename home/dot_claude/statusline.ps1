# Claude Code status line: model | folder | git branch
$j = [Console]::In.ReadToEnd() | ConvertFrom-Json
$dir = $j.workspace.current_dir
$out = "$($j.model.display_name) | $(Split-Path $dir -Leaf)"
$branch = git -C $dir branch --show-current 2>$null
if ($branch) { $out += " | $branch" }
Write-Output $out
