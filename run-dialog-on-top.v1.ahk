#NoEnv
#SingleInstance Force
#Persistent
Menu, Tray, Icon, shell32.dll, 25 ; the familiar Run dialog icon
Menu, Tray, Tip, Show Explorer's Run Dialog on Top

; WinEvent constants (winuser.h)
EVENT_OBJECT_SHOW := 0x8002
WINEVENT_SKIPOWNPROCESS := 0x0002
OBJID_WINDOW := 0

; processes to bring to front (keys are case-insensitive in v1)
allowed := {}
allowed["explorer.exe"] := true

; uncomment to detect Windows Task Manager's "Create new task" dialog too
; allowed["taskmgr.exe"] := true

cb := RegisterCallback("OnShow", "", 7)
hook := DllCall("SetWinEventHook"
    , "UInt", EVENT_OBJECT_SHOW   ; eventMin
    , "UInt", EVENT_OBJECT_SHOW   ; eventMax
    , "Ptr", 0                    ; hmodWinEventProc (out-of-context callback)
    , "Ptr", cb                   ; pfnWinEventProc
    , "UInt", 0                   ; idProcess (all)
    , "UInt", 0                   ; idThread (all)
    , "UInt", WINEVENT_SKIPOWNPROCESS
    , "Ptr")
return

; bring a dialog window (window class #32770) to the front if it belongs to
; an allowed process and contains a ComboBox
OnShow(hHook, event, hwnd, idObject, idChild, thread, time) {
    global allowed, OBJID_WINDOW
    if (idObject != OBJID_WINDOW)
        return
    try {
        WinGetClass, cls, ahk_id %hwnd%
        if (cls != "#32770")
            return
        WinGet, proc, ProcessName, ahk_id %hwnd%
        if !allowed.HasKey(proc)
            return
        ControlGet, hCtl, Hwnd,, ComboBox1, ahk_id %hwnd%
        if (ErrorLevel)
            return
        WinSet, AlwaysOnTop, On, ahk_id %hwnd%
    }
}
