# Creates the SendTo shortcuts. They are made on each machine because .lnk files embed machine details.
$ErrorActionPreference = 'Stop'
$sendTo = "$env:APPDATA\Microsoft\Windows\SendTo"
$bin = "$HOME\.local\bin"
$wt = "$HOME\scoop\shims\wt.exe"
$icon = '%SystemRoot%\System32\SHELL32.dll,299'

$shortcuts = @(
    @{ Name = 'DIFF-DELTA'; Target = $wt; Arguments = "cmd /c $bin\diff-delta.cmd" }
    @{ Name = 'DIFF-DELTA-FULL'; Target = $wt; Arguments = "--fullscreen cmd /c $bin\diff-delta.cmd" }
    @{ Name = 'DIFF-TASTIC'; Target = $wt; Arguments = "cmd /c $bin\difft.cmd" }
    @{ Name = 'RPA-PEEK'; Target = "$bin\rpa_peek.cmd"; Arguments = '' }
)

$shell = New-Object -ComObject WScript.Shell
foreach ($s in $shortcuts) {
    $lnk = $shell.CreateShortcut("$sendTo\$($s.Name).lnk")
    $lnk.TargetPath = $s.Target
    $lnk.Arguments = $s.Arguments
    $lnk.WorkingDirectory = $bin
    $lnk.IconLocation = $icon
    $lnk.Save()
}
