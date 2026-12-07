# SeratoDJ Keymaps to DJay Pro

Use **Serato DJ Pro's keyboard shortcuts in djay Pro for Windows**.

djay Pro for Windows doesn't let you remap its keyboard shortcuts (only the Mac version does). This project adds a small [AutoHotkey v2](https://www.autohotkey.com) script that translates Serato's default keys into djay's shortcuts. It only does anything while djay Pro is the active window; every other app gets your normal keys.

> Not affiliated with Serato or Algoriddim. "Serato DJ" and "djay Pro" are trademarks of their owners.

## Install

Open **PowerShell** (no admin needed) and run:

```powershell
irm https://raw.githubusercontent.com/2080216/SeratoDJ-Keymaps-to-DJay-Pro/main/install.ps1 | iex
```

The installer:

- installs AutoHotkey v2 for your user account (via winget), if you don't have it already
- copies the script to `%LOCALAPPDATA%\SeratoDJ-Keymaps-to-DJay-Pro`
- adds a **djay Pro (Serato keys)** shortcut to the Start menu and Desktop

Open djay with that shortcut. It starts the key translation, opens djay Pro (or just turns the keys on, if djay is already running), and quits automatically when you close djay.

**Tip:** right-click the shortcut in the Start menu, choose **Pin to taskbar**, and unpin the plain djay icon. If you open djay the old way, the Serato keys aren't active.

You can also download the repo as a ZIP, unzip it, and run `.\install.ps1` (add `-NoDesktopShortcut` to skip the Desktop shortcut). If Windows blocks the downloaded script, run `Unblock-File .\install.ps1` first.

## Key map

| Serato key (left / right deck) | djay action |
|---|---|
| W / S | Play/Pause |
| Q / A | Reverse |
| 1–4 / 6–9 | Hot cues 1–4 (djay has 4 per deck). Hold to play from the cue on a paused deck; release to return to it, like holding the on-screen pad |
| Ctrl+1–4 / Ctrl+6–9 | Set hot cue |
| T, Y / G, H | Pitch bend −/+ (hold) |
| F5 / F10 | Key lock |
| I / K | Jump to start point (Serato's temporary cue) |
| Alt+E, Alt+R / Alt+D, Alt+F | Skip backward / forward |
| Shift+← / Shift+→ | Load the selected track |
| Ctrl+Shift+← / Ctrl+Shift+→ | Duplicate song (Serato's instant double) |
| [ / ' | Auto loop on/off |
| Alt+[ / Alt+' | Reloop |
| O, P / L, ; | Loop in / loop out |
| Alt+1–5 / Alt+6–0 | Auto loop (djay uses its current loop length) |
| Z X C V B N | Play sample slots 1–6 |

Serato keys with no djay equivalent do nothing, so they can't set off a different djay action. Those are hot cue 5/0, censor (U/J), sample slots 7–8 (M and comma), and waveform zoom (− and =), which would otherwise change djay's volume.

**Special keys**

- **Search box**: while the cursor is in djay's search box, the translation pauses so letters type normally. Click it, or press **Ctrl+F** to jump there. Click anywhere else and the Serato keys come back on; after Ctrl+F, Enter, Esc or Tab also turns them back on. A tooltip shows each switch, and the tray icon's tooltip says "paused (search)".
- **Ctrl+Alt+K**: turns the whole layer on or off.

While the script runs, djay's own shortcuts on keys that Serato uses stop working. For example, djay's sync key is now Serato's hot cue 2; use the on-screen Sync button instead.

## Requirements

- Windows 10 or 11
- djay Pro from the Microsoft Store. Mapped against **djay Pro 6.0**; later versions may change djay's shortcuts.
- A US keyboard layout (keys are matched by their US positions)

## Customize

Edit `%LOCALAPPDATA%\SeratoDJ-Keymaps-to-DJay-Pro\SeratoDJ-Keymaps.ahk`. Each line has a comment saying what it does. Then right-click the green **H** tray icon and choose **Reload Script**. djay's own shortcut list is in djay under **Settings → Keyboard Shortcuts**.

## Uninstall

```powershell
irm https://raw.githubusercontent.com/2080216/SeratoDJ-Keymaps-to-DJay-Pro/main/uninstall.ps1 | iex
```

This removes the script and shortcuts. AutoHotkey stays installed; remove it in **Settings → Apps** if you don't need it.
