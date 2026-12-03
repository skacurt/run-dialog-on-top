#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
TraySetIcon "shell32.dll", 25 ; the familiar Run dialog icon
A_IconTip := "Show Explorer's Run Dialog on Top"

; WinEvent constants (winuser.h)
EVENT_OBJECT_SHOW := 0x8002
WINEVENT_SKIPOWNPROCESS := 0x0002
OBJID_WINDOW := 0

; processes to bring to front
allowed := Map()
allowed.CaseSense := "Off"

; expecting to detect Windows Explorer's "Run" dialog
allowed["explorer.exe"] := true

; uncomment to detect Windows Task Manager's "Create new task" dialog too
; allowed["taskmgr.exe"] := true

cb := CallbackCreate(OnShow, , 7)
hook := DllCall("SetWinEventHook"
    , "UInt", EVENT_OBJECT_SHOW   ; eventMin
    , "UInt", EVENT_OBJECT_SHOW   ; eventMax
    , "Ptr", 0                    ; hmodWinEventProc (out-of-context callback)
    , "Ptr", cb                   ; pfnWinEventProc
    , "UInt", 0                   ; idProcess (all)
    , "UInt", 0                   ; idThread (all)
    , "UInt", WINEVENT_SKIPOWNPROCESS)

; bring a dialog window (window class #32770) to the front if it belongs to
; an allowed process and contains a ComboBox
OnShow(hHook, event, hwnd, idObject, idChild, thread, time) {
    if (idObject != OBJID_WINDOW)
        return
    try {
        if WinGetClass(hwnd) != "#32770"
            return
        if !allowed.Has(WinGetProcessName(hwnd))
            return
        ControlGetHwnd("ComboBox1", hwnd)
        WinSetAlwaysOnTop 1, hwnd
    }
}
