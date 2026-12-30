#!/bin/bash
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP
systemctl --user restart wireplumber

pgrep -x waybar >/dev/null || waybar &
pgrep -f waybar-dock >/dev/null || /home/TextData/.local/bin/waybar-dock &
pgrep -x mako >/dev/null || mako &
pgrep -x awww-daemon >/dev/null || awww-daemon &
pgrep -x radiqd >/dev/null || radiqd &

if ! pgrep -f "wall-loop" >/dev/null; then
    bash -c 'exec -a wall-loop bash -c "sleep 1; while true; do ~/.local/bin/wall-next; sleep 3600; done"' &
fi
