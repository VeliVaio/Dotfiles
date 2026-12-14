#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$HOME/Dotfiles"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%F_%H-%M-%S)"

link_file() {
    local src="$1"
    local dst="$2"
    [ -e "$src" ] || return 0
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dst" "$BACKUP_DIR/"
    fi
    ln -sfn "$src" "$dst"
}

echo "==> Essentiële pakketten installeren..."
sudo apt update
sudo apt install -y \
    eza bat ripgrep fd-find zoxide fzf \
    mako-notifier libnotify-bin hyprlock hypridle \
    grim slurp wl-clipboard cliphist \
    pavucontrol blueman network-manager-gnome

echo "==> Configuratiebestanden koppelen..."
link_file "$DOTFILES/.bashrc" "$HOME/.bashrc"
link_file "$DOTFILES/hypr/hyprland.conf" "$HOME/.config/hypr/hyprland.conf"
link_file "$DOTFILES/hypr/hyprlock.conf" "$HOME/.config/hypr/hyprlock.conf"
link_file "$DOTFILES/hypr/hypridle.conf" "$HOME/.config/hypr/hypridle.conf"
link_file "$DOTFILES/waybar/config.jsonc" "$HOME/.config/waybar/config.jsonc"
link_file "$DOTFILES/waybar/style.css" "$HOME/.config/waybar/style.css"
link_file "$DOTFILES/mako/config" "$HOME/.config/mako/config"
link_file "$DOTFILES/wofi/config" "$HOME/.config/wofi/config"
link_file "$DOTFILES/wofi/style.css" "$HOME/.config/wofi/style.css"
link_file "$DOTFILES/nvim/init.lua" "$HOME/.config/nvim/init.lua"

echo "==> systemd waybar.service maskeren voor COSMIC-compatibiliteit..."
systemctl --user mask waybar.service >/dev/null 2>&1 || true

echo "==> Donker GTK-voorkeur instellen..."
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
fi

echo "==> Klaar! Back-up (indien nodig) staat in: $BACKUP_DIR"
