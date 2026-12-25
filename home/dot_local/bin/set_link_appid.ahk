; Sets the taskbar ID (System.AppUserModel.ID) of a shortcut: set_link_appid.ahk <link> <id>
#NoTrayIcon
link := A_Args[1], id := A_Args[2]
VarSetCapacity(iid, 16), VarSetCapacity(key, 20), VarSetCapacity(value, 24, 0)
DllCall("ole32\CLSIDFromString", "WStr", "{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}", "Ptr", &iid)
DllCall("propsys\PSGetPropertyKeyFromName", "WStr", "System.AppUserModel.ID", "Ptr", &key)
if DllCall("shell32\SHGetPropertyStoreFromParsingName", "WStr", link, "Ptr", 0, "Int", 2, "Ptr", &iid, "Ptr*", store)
    ExitApp 1
NumPut(31, value, 0, "UShort"), NumPut(&id, value, 8, "Ptr")
; S_FALSE (1) means that the ID is already set, only negative results are errors
failed := DllCall(NumGet(NumGet(store + 0) + 6 * A_PtrSize), "Ptr", store, "Ptr", &key, "Ptr", &value) < 0
failed := failed || DllCall(NumGet(NumGet(store + 0) + 7 * A_PtrSize), "Ptr", store) < 0
ObjRelease(store)
ExitApp % failed ? 1 : 0
