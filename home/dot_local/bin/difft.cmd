@echo off
setlocal

set "A=%~1"
set "B=%~2"
set "SWAP="
if /i "%~nx1" GTR "%~nx2" set SWAP=1
if /i "%~nx1"=="%~nx2" if /i "%~1" GTR "%~2" set SWAP=1
if defined SWAP set "A=%~2" & set "B=%~1"

for /f "tokens=2 delims=: " %%w in ('mode con ^| findstr /i "Columns"') do set W=%%w

difft.exe --color always --sort-paths --width %W% "%A%" "%B%" | less -iqR
