# Show Explorer's Run Dialog on Top

An AutoHotkey script that keeps Windows Explorer's **Run** dialog (Win+R) on top of other windows, so it never opens hidden behind an always-on-top window such as a Picture-in-Picture player.

## The story

Browser Picture-in-Picture windows are always on top, and I keep mine parked in the bottom-left corner of the screen. The Run dialog opens in that very corner, right above the taskbar. Every time I pressed Win+R, the dialog appeared *behind* the PiP window: focused and ready for typing, but invisible.

This script fixes that. The moment a Run dialog is shown, it is made topmost, so it always appears above the PiP window.

## Versions

| File | AutoHotkey version | Windows |
| --- | --- | --- |
| `run-dialog-on-top.v2.ahk` | [v2.0](https://www.autohotkey.com/download/) | Windows 7 and later |
| `run-dialog-on-top.v1.ahk` | [v1.1](https://www.autohotkey.com/download/1.1/) | For people who still run v1 scripts |

Both files do the same thing. AutoHotkey v2 is not backward compatible with v1, so the script is provided in both syntaxes. If you are not sure which one to use, use the v2 file.

## How it works

The script registers a WinEvent hook with `SetWinEventHook` and listens for `EVENT_OBJECT_SHOW`. For every window that gets shown, it checks that:

1. the window class is `#32770` (the standard dialog class),
2. the window belongs to an allowed process (`explorer.exe` by default),
3. the window contains a `ComboBox1` control (the input box of the Run dialog).

If all three conditions match, the window is set to always-on-top.

Because it uses an event hook instead of polling, it has practically no CPU overhead.

## Usage

1. Install AutoHotkey (v2 for the `.v2.ahk` file, v1.1 for the `.v1.ahk` file).
2. Double-click the script file to run it. A Run dialog icon appears in the tray.
3. Press Win+R. The dialog now shows up above any always-on-top window.

To start it automatically with Windows, put a shortcut to the script in your Startup folder (press Win+R, type `shell:startup`, and press Enter).

## Task Manager's "Create new task" dialog

Task Manager's "Create new task" dialog has the same problem. To handle it too, uncomment this line in the script (same line in both versions):

```
allowed["taskmgr.exe"] := true
```

Task Manager normally runs elevated. If the dialog is not brought to the front, try running the script as administrator.

## Customization

The processes to handle are listed in the `allowed` map near the top of the script. Add any other process name whose dialog should be brought to the front, as long as it is a `#32770` dialog containing a `ComboBox1`.

## Constants used

| Constant | Value | Purpose |
| --- | --- | --- |
| `EVENT_OBJECT_SHOW` | `0x8002` | Event fired when a window is shown |
| `WINEVENT_SKIPOWNPROCESS` | `0x2` | Ignore events from the script's own process |
| `OBJID_WINDOW` | `0` | The event refers to the window itself, not a child object |

## License

MIT
