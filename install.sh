#!/bin/bash
set -e
yay -S --needed --noconfirm - < pkglist.txt

mkdir -p "$HOME/.config/systemd/user" "$HOME/.local/bin" "$HOME/.local/share/applications"
cp -r hypr waybar radiq alacritty yazi "$HOME/.config/"
cp -r systemd-user/* "$HOME/.config/systemd/user/"
cp -r local-bin/* "$HOME/.local/bin/"
cp -r applications/* "$HOME/.local/share/applications/"
[ -f user-paths.env.example ] && [ ! -f "$HOME/.config/user-paths.env" ] && cp user-paths.env.example "$HOME/.config/user-paths.env"
cp zshrc.bak "$HOME/.zshrc"
chmod +x "$HOME/.local/bin/"*

gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
gsettings set org.nemo.preferences default-folder-viewer 'list-view' 2>/dev/null || true
gsettings set org.nemo.preferences show-location-entry true 2>/dev/null || true
gsettings set org.nemo.preferences sort-directories-first true 2>/dev/null || true
gsettings set org.nemo.window-state start-with-menu-bar false 2>/dev/null || true
gsettings set org.nemo.window-state start-with-status-bar false 2>/dev/null || true

systemctl --user daemon-reload
systemctl --user enable --now waybar.service waybar-dock.service mako.service awww-daemon.service radiqd.service wall-next.timer
echo "Готово! Настрой свои пути в ~/.config/user-paths.env и перезапусти Hyprland (hyprctl reload)."
