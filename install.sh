#!/bin/bash
set -e
yay -S --needed --noconfirm - < pkglist.txt

mkdir -p "$HOME/.config/systemd/user" "$HOME/.local/bin" "$HOME/.local/share/applications"
cp -r hypr waybar radiq alacritty "$HOME/.config/"
cp -r systemd-user/* "$HOME/.config/systemd/user/"
cp -r local-bin/* "$HOME/.local/bin/"
[ -f user-paths.env.example ] && [ ! -f "$HOME/.config/user-paths.env" ] && cp user-paths.env.example "$HOME/.config/user-paths.env"
cp zshrc.bak "$HOME/.zshrc"
chmod +x "$HOME/.local/bin/"*

systemctl --user daemon-reload
systemctl --user enable --now waybar.service waybar-dock.service mako.service awww-daemon.service radiqd.service wall-next.timer
echo "Готово! Настрой свои пути в ~/.config/user-paths.env и перезапусти Hyprland (hyprctl reload)."
