#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_BIN="$HOME/.local/bin"

info()  { printf "\033[38;2;122;162;247m[info]\033[0m %s\n" "$*"; }
ok()    { printf "\033[38;2;158;206;106m[ok]\033[0m   %s\n" "$*"; }
warn()  { printf "\033[38;2;224;175;104m[warn]\033[0m %s\n" "$*"; }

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

info "Dotfiles koppelen vanuit $DOTFILES_DIR..."

# Configuratie en dotfiles
link_item "$DOTFILES_DIR/.config/waybar" "$HOME/.config/waybar"
link_item "$DOTFILES_DIR/.config/hypr" "$HOME/.config/hypr"
link_item "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
link_item "$DOTFILES_DIR/.bash_aliases" "$HOME/.bash_aliases"
link_item "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"

# vfetch koppelen
if [[ -f "$HOME/Projects/vfetch/vfetch.py" ]]; then
  chmod +x "$HOME/Projects/vfetch/vfetch.py"
  link_item "$HOME/Projects/vfetch/vfetch.py" "$LOCAL_BIN/vfetch"
elif [[ -f "$DOTFILES_DIR/vfetch.py" ]]; then
  chmod +x "$DOTFILES_DIR/vfetch.py"
  link_item "$DOTFILES_DIR/vfetch.py" "$LOCAL_BIN/vfetch"
else
  warn "Geen vfetch.py gevonden in ~/Projects/vfetch of $DOTFILES_DIR"
fi

# Basis-status voor GIMP 3.2.2 en ComfyUI
if command -v gimp >/dev/null 2>&1; then
  ok "GIMP gevonden: $(gimp --version 2>/dev/null | head -n 1)"
else
  warn "GIMP niet gevonden in PATH"
fi

if [[ -d "$HOME/Projects/ComfyUI" ]]; then
  ok "ComfyUI-map aanwezig: $HOME/Projects/ComfyUI"
else
  warn "ComfyUI-map niet gevonden op ~/Projects/ComfyUI"
fi

# Herlaad Waybar indien actief
if pgrep -x waybar >/dev/null 2>&1; then
  pkill -x waybar || true
  nohup waybar >/dev/null 2>&1 &
  ok "Waybar herstart"
fi

ok "install.sh voltooid."
