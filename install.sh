#!/bin/bash
set -e
echo "Установка пакетов из pkglist.txt..."
yay -S --needed --noconfirm - < pkglist.txt

echo "Копирование конфигов..."
mkdir -p ~/.config ~/.local/bin
cp -r hypr waybar radiq alacritty rofi ~/.config/
cp -r local-bin/* ~/.local/bin/
cp zshrc.bak ~/.zshrc
chmod +x ~/.local/bin/*

echo "Готово! Перезапусти Hyprland (hyprctl reload)."
