#!/bin/bash
exec 9>/tmp/autostart.lock
flock -n 9 || exit 0

sleep 0.5
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
systemctl --user restart wireplumber

pgrep -x waybar >/dev/null || waybar >/dev/null 2>&1 &
pgrep -f waybar-dock >/dev/null || $HOME/.local/bin/waybar-dock >/dev/null 2>&1 &
pgrep -x mako >/dev/null || mako >/dev/null 2>&1 &
pgrep -x awww-daemon >/dev/null || awww-daemon >/dev/null 2>&1 &
pgrep -x radiqd >/dev/null || radiqd >/dev/null 2>&1 &

if ! pgrep -f "wall-loop" >/dev/null; then
    bash -c 'exec -a wall-loop bash -c "sleep 1.5; while true; do $HOME/.local/bin/wall-next; sleep 3600; done"' >/dev/null 2>&1 &
fi
