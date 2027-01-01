# Arch Linux + Hyprland Dotfiles

Minimal dark multi-monitor setup on Arch Linux following the **K.I.S.S.** principle.

## Features

- **Window Manager:** Hyprland configured in Lua with atomic multi-monitor workspace switching (`1..0`)
- **Top Bar:** Waybar across all connected displays with active workspace indicator, clock, system tray, and auto-hiding `mpv` music pill
- **AppDock:** Custom GTK3 LayerShell dock driven by Hyprland `.socket2.sock` events (groups same-class windows with badge counters, auto-hides when empty)
- **Launcher:** Radiq radial launcher (`SUPER + A`) for quick app access
- **Wallpapers & Audio:** Smooth multi-monitor wallpaper transitions (`awww`) via `systemd --user` timers and background `mpv` IPC playback
- **Portable Paths:** Personal directories isolated in `~/.config/user-paths.env` with standard XDG fallbacks

## Preview

### Desktop & Custom AppDock

![Desktop](https://github.com/Text-Data/arch-hyprland-dotfiles/raw/main/screenshots/desktop.png)

### Radial Launcher (`SUPER + A`)

![Radial Menu](https://github.com/Text-Data/arch-hyprland-dotfiles/raw/main/screenshots/radial-menu.png)

## Keybindings

### System & Windows
- `SUPER + Q` — Open terminal (Alacritty)
- `SUPER + C` — Close active window
- `SUPER + B` — Open browser (Firefox)
- `SUPER + E` — Open file manager (Nemo)
- `SUPER + SHIFT + E` — Open terminal file manager (Yazi)
- `SUPER + F` — Toggle fullscreen
- `SUPER + T` — Toggle floating mode
- `SUPER + P` — Toggle blur & opacity
- `SUPER + A` — Open radial launcher (Radiq)
- `SUPER + W` — Switch wallpaper folder
- `SUPER + L` — Lock screen (`hyprlock`)
- `SUPER + M` — Exit Hyprland
- `SUPER + F1` — Open keybindings cheatsheet
- `SUPER + 1..0` — Switch synced workspace layer across all monitors
- `SUPER + SHIFT + 1..0` — Move active window to workspace layer
- `SUPER + SHIFT + A / D` — Move active window to left / right monitor
- `SUPER + CTRL + 1..0` — Focus app from dock by index
- `SUPER + LMB / RMB` — Drag / resize window
- `Print` — Freeze screen and screenshot selected region to clipboard
- `Shift + Print` — Screenshot active monitor to clipboard
- `Ctrl + Shift + Esc` — Task manager (btop)

### Background Music (`mpv`)
- `SUPER + SHIFT + M` — Start or toggle playback of music library
- `SUPER + Up` — Play / Pause
- `SUPER + Down` — Cycle repeat mode (Playlist / Single Track / Off)
- `SUPER + Shift + Down` — Toggle random order (On / Off)
- `SUPER + Left` — Previous track
- `SUPER + Right` — Next track

## Installation

1. Clone the repository and run the installer:
```bash
git clone https://github.com/Text-Data/arch-hyprland-dotfiles.git
cd arch-hyprland-dotfiles
./install.sh
