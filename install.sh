#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"

info()  { printf "\033[38;2;122;162;247m[info]\033[0m %s\n" "$*"; }
ok()    { printf "\033[38;2;158;206;106m[ok]\033[0m   %s\n" "$*"; }
warn()  { printf "\033[38;2;224;175;104m[warn]\033[0m %s\n" "$*"; }

# 1. Basisdesktop, shortcut-apps en terminal tools
PACKAGES=(
  hyprland
  waybar
  fuzzel
  hyprpaper
  kitty
  wl-clipboard
  cliphist
  grim
  slurp
  swappy
  libnotify-bin
  brightnessctl
  pamixer
  playerctl
  flatpak
  git
  curl
  python3
  neovim
  ripgrep
  btop
  unzip
)

if command -v apt >/dev/null 2>&1; then
  info "Basispakketten, shortcut-apps en terminal tools installeren via apt..."
  sudo apt update
  sudo apt install -y "${PACKAGES[@]}"
  ok "Alle apt-pakketten geïnstalleerd."
fi

link_item() {
  local src="$1"
  local dst="$2"

  if [[ ! -e "$src" ]]; then
    warn "Bron ontbreekt, overgeslagen: $src"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    ln -sfn "$src" "$dst"
    ok "Symlink bijgewerkt: $dst -> $src"
    return 0
  fi

  if [[ -e "$dst" ]]; then
    local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$backup"
    warn "Bestaand pad verplaatst naar back-up: $backup"
  fi

  ln -s "$src" "$dst"
  ok "Gekoppeld: $dst -> $src"
}

# 2. Configuraties, scripts en dotfiles koppelen
info "Dotfiles koppelen vanuit $DOTFILES_DIR..."
link_item "$DOTFILES_DIR/.config/waybar" "$HOME/.config/waybar"
link_item "$DOTFILES_DIR/.config/hypr" "$HOME/.config/hypr"
link_item "$DOTFILES_DIR/.config/fuzzel" "$HOME/.config/fuzzel"
link_item "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
link_item "$DOTFILES_DIR/.bash_aliases" "$HOME/.bash_aliases"
link_item "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"
mkdir -p "$HOME/Pictures/Screenshots"

# Eigen scripts in ~/.local/bin koppelen indien aanwezig in ~/Dotfiles
for script_name in hypr-show-desktop wofi-wallpaper; do
  if [[ -f "$DOTFILES_DIR/.local/bin/$script_name" ]]; then
    chmod +x "$DOTFILES_DIR/.local/bin/$script_name"
    link_item "$DOTFILES_DIR/.local/bin/$script_name" "$LOCAL_BIN/$script_name"
  elif [[ -f "$DOTFILES_DIR/$script_name" ]]; then
    chmod +x "$DOTFILES_DIR/$script_name"
    link_item "$DOTFILES_DIR/$script_name" "$LOCAL_BIN/$script_name"
  fi
done

# 3. vfetch ophalen en koppelen
if [[ ! -d "$HOME/Projects/vfetch" ]]; then
  info "vfetch clonen naar ~/Projects/vfetch..."
  mkdir -p "$HOME/Projects"
  git clone https://github.com/VeliVaio/vfetch.git "$HOME/Projects/vfetch" || warn "vfetch clonen mislukt"
fi

if [[ -f "$HOME/Projects/vfetch/vfetch.py" ]]; then
  chmod +x "$HOME/Projects/vfetch/vfetch.py"
  link_item "$HOME/Projects/vfetch/vfetch.py" "$LOCAL_BIN/vfetch"
fi

# 4. Waybar herladen indien actief
if pgrep -x waybar >/dev/null 2>&1; then
  pkill -x waybar || true
  nohup waybar >/dev/null 2>&1 &
  ok "Waybar herstart"
fi

ok "Klaar. Start Hyprland of reboot om 1-op-1 verder te werken."

# Hyprland in-window fullscreen toggle script
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/Dotfiles/.local/bin/hypr-toggle-window-max.sh" "$HOME/.local/bin/hypr-toggle-window-max.sh"
chmod +x "$HOME/Dotfiles/.local/bin/hypr-toggle-window-max.sh"
