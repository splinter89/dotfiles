# Hardlinks the Notepad4 settings from scoop's persist folder into %LOCALAPPDATA%\Notepad4, where the copy in C:\Program Files\Notepad2 reads them
$ErrorActionPreference = 'Stop'

$local = "$env:LOCALAPPDATA\Notepad4"
New-Item -ItemType Directory -Force $local | Out-Null
foreach ($name in 'matepath.ini', 'Notepad4 DarkTheme.ini', 'Notepad4.ini') {
    New-Item -ItemType HardLink -Force -Path "$local\$name" -Target "$HOME\scoop\persist\notepad4\$name" | Out-Null
}
