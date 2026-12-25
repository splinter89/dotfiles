#NoEnv
#UseHook
; #Warn
#SingleInstance Force
SendMode Input
SetTitleMatchMode, 2
SetBatchLines, -1
SetWinDelay, -1
CoordMode, Mouse, Screen
DllCall("SetProcessDpiAwarenessContext", "ptr", -4) ; per-monitor, whole process

hVD := DllCall("LoadLibrary", "str", A_ScriptDir "\VirtualDesktopAccessor.dll", "ptr")
pGoTo := DllCall("GetProcAddress", "ptr", hVD, "astr", "GoToDesktopNumber", "ptr")
pMove := DllCall("GetProcAddress", "ptr", hVD, "astr", "MoveWindowToDesktopNumber", "ptr")
pCount := DllCall("GetProcAddress", "ptr", hVD, "astr", "GetDesktopCount", "ptr")
pCreate := DllCall("GetProcAddress", "ptr", hVD, "astr", "CreateDesktop", "ptr")

; Private working dirs (TerminalDir, ZedDir), placed by chezmoi
#Include *i %A_ScriptDir%\private.ahk


; Win+PgDn - minimize window
#PgDn::
Send, {Win Up}
Send, !{Space}
Sleep, 200
Send, n
return


; Win+C - open browser, focus address bar
#c::
Run, "C:\Users\splin\AppData\Local\Vivaldi\Application\vivaldi.exe" --disable-features=PdfSearchify
Sleep, 300
Send, +{Tab}
return


; Ctrl+Alt+T - terminal
^!t::Run, C:\Windows\system32\cmd.exe, %TerminalDir%

; F12 - quake terminal
F12::Run, C:\Users\splin\scoop\apps\cmder\current\Cmder.exe, %TerminalDir%

; Win+Enter - nushell in windows terminal
#Enter::Run, wt, %TerminalDir%


; Win+O - obsidian
#o::Run, "C:\Program Files\Obsidian\Obsidian.exe"


; Win+K - keepassxc (instead of the Windows "Connect" panel)
#k::Run, "C:\Program Files\KeePassXC\KeePassXC.exe"


; Win+M - mindwtr
#M::Run, C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\Users\splin\.local\bin\mindwtr-git.ps1", C:\Users\splin\AppData\Local\Mindwtr


; Win+N - notepad
#N::Run, C:\Users\splin\scoop\apps\notepad4\current\Notepad4.exe


; Win+S - smartgit
#S::RunOrActivate("C:\Users\splin\scoop\apps\smartgit\current\bin\smartgit.exe", "SmartGit")


; Win+Z - zed
#Z::Run, C:\Users\splin\scoop\apps\zed\current\Zed.exe, %ZedDir%


; Starts the app in its own folder, or switches to its window if it's already running
; title is a part of the window title, so that the app's hidden helper windows don't match
RunOrActivate(path, title) {
    SplitPath, path, exe, dir
    Process, Exist, %exe%
    if (!ErrorLevel) {
        Run, "%path%", %dir%
        return
    }

    ; Finds the window on other virtual desktops too
    DetectHiddenWindows, On
    WinActivate, %title% ahk_exe %exe%
}


; Pause - pause and inc speed twice
#IfWinActive YouTube ahk_exe vivaldi.exe
Pause::
Send k+.+.
return
#IfWinActive


; Space - pause
#IfWinActive YouTube ahk_exe vivaldi.exe
Space::k
#IfWinActive


; Home - scroll to start
#IfWinActive YouTube ahk_exe vivaldi.exe
Home::0
#IfWinActive


; Ctrl+` - quick commands
#If WinActive("ahk_exe vivaldi.exe")
^`::^e
Return
#If


; Win+F - maximize window
#f::
{
	WinGetActiveTitle, title
	WinGet, maximized, MinMax, %title%
	if (maximized)
		WinRestore, %title%
	else
		WinMaximize, %title%
	return
}


; Win+Q - close
#q::Send, !{F4}


; Win+1..9 - switch to workspace
; $#1::GoDesk(0)
; $#2::GoDesk(1)
; $#3::GoDesk(2)
; $#4::GoDesk(3)
; $#5::GoDesk(4)
; $#6::GoDesk(5)
; $#7::GoDesk(6)
; $#8::GoDesk(7)
; $#9::GoDesk(8)
; $#0::GoDesk(9)

; Win+Shift+1..0 - move to workspace
$#+1::MoveDesk(0)
$#+2::MoveDesk(1)
$#+3::MoveDesk(2)
$#+4::MoveDesk(3)
$#+5::MoveDesk(4)
$#+6::MoveDesk(5)
$#+7::MoveDesk(6)
$#+8::MoveDesk(7)
$#+9::MoveDesk(8)
$#+0::MoveDesk(9)

EnsureDesk(n) {
    global pCount, pCreate
    count := DllCall(pCount, "int")
    tries := 0
    while (count <= n && tries < 12) {
        if (pCreate)
            DllCall(pCreate, "int")
        else {
            Send, ^#d
            Sleep, 200
        }
        count := DllCall(pCount, "int")
        tries++
    }
}

GoDesk(n) {
    global pGoTo
    EnsureDesk(n)
    DllCall(pGoTo, "int", n)
    Send, {Blind}{vk07}
}

MoveDesk(n) {
    global pMove, pGoTo
    WinGet, hwnd, ID, A
    EnsureDesk(n)
    DllCall(pMove, "ptr", hwnd, "int", n)
    DllCall(pGoTo, "int", n)
    Sleep, 50
    WinActivate, ahk_id %hwnd%
    Send, {Blind}{vk07}
}


; Win+LMB drag - move window
#LButton::
    MouseGetPos,,, winID
    WinGet, state, MinMax, ahk_id %winID%
    if (state = 1)
        return
    WinActivate, ahk_id %winID%
    VarSetCapacity(pt, 8), VarSetCapacity(rc, 16)
    DllCall("GetCursorPos", "ptr", &pt)
    lastX := NumGet(pt, 0, "int"), lastY := NumGet(pt, 4, "int")
    while GetKeyState("LButton", "P") {
        DllCall("GetCursorPos", "ptr", &pt)
        cx := NumGet(pt, 0, "int"), cy := NumGet(pt, 4, "int")
        if (cx != lastX || cy != lastY) {
            DllCall("GetWindowRect", "ptr", winID, "ptr", &rc)
            DllCall("SetWindowPos", "ptr", winID, "ptr", 0
                , "int", NumGet(rc, 0, "int") + cx - lastX
                , "int", NumGet(rc, 4, "int") + cy - lastY
                , "int", 0, "int", 0, "uint", 0x15)
            lastX := cx, lastY := cy
        }
        Sleep, 1
    }
    Send, {Blind}{vk07}
return


; Win+RMB drag - resize window
#RButton::
    MouseGetPos, mx, my, winID
    WinGet, state, MinMax, ahk_id %winID%
    if (state = 1)
        return
    WinGetPos,,, ww, wh, ahk_id %winID%
    WinActivate, ahk_id %winID%
    while GetKeyState("RButton", "P") {
        MouseGetPos, cx, cy
        DllCall("SetWindowPos", "ptr", winID, "ptr", 0
            , "int", 0, "int", 0
            , "int", ww + cx - mx, "int", wh + cy - my
            , "uint", 0x16) ; NOMOVE|NOZORDER|NOACTIVATE
        Sleep, 1
    }
    Send, {Blind}{vk07}
return
