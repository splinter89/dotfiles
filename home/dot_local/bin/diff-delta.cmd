@echo off
setlocal

rem --keep-order keeps the given order (old file first), otherwise files are sorted by name
set "KEEP="
if "%~1"=="--keep-order" set KEEP=1 & shift

set "A=%~1"
set "B=%~2"
set "SWAP="
if defined KEEP goto diff
if /i "%~nx1" GTR "%~nx2" set SWAP=1
if /i "%~nx1"=="%~nx2" if /i "%~1" GTR "%~2" set SWAP=1
if defined SWAP set "A=%~2" & set "B=%~1"

:diff
git diff --no-index -- "%A%" "%B%"
rem git exits with 1 when the files differ, which keeps Windows Terminal open
exit /b 0
