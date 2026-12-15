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

install_cli_tools() {
  local packages=(git curl gawk make fzf bat ripgrep zoxide eza)
  local missing=()

  for pkg in "${packages[@]}"; do
    if ! dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
      missing+=("$pkg")
    fi
  done

  if ((${#missing[@]} > 0)); then
    info "CLI-pakketten installeren via apt: ${missing[*]}"
    sudo apt-get update
    sudo apt-get install -y "${missing[@]}"
    ok "CLI-pakketten geïnstalleerd"
  else
    ok "Alle CLI-pakketten (fzf, bat, ripgrep, zoxide, eza) al geïnstalleerd"
  fi

  mkdir -p "$LOCAL_BIN"
  if command -v batcat >/dev/null 2>&1 && [[ ! -L "$LOCAL_BIN/bat" && ! -e "$LOCAL_BIN/bat" ]]; then
    ln -s "$(command -v batcat)" "$LOCAL_BIN/bat"
    ok "Symlink aangemaakt: $LOCAL_BIN/bat -> $(command -v batcat)"
  fi
}

install_blesh() {
  if [[ -f "$HOME/.local/share/blesh/ble.sh" ]]; then
    ok "ble.sh al geïnstalleerd in ~/.local/share/blesh"
    return 0
  fi

  if ! command -v git >/dev/null 2>&1 || ! command -v make >/dev/null 2>&1; then
    warn "git of make ontbreekt; ble.sh overgeslagen"
    return 0
  fi

  info "ble.sh installeren..."
  local tmp_ble
  tmp_ble="$(mktemp -d)"
  git clone --recursive --depth 1 --shallow-submodules \
    https://github.com/akinomyoga/ble.sh.git "$tmp_ble/ble.sh"
  make -C "$tmp_ble/ble.sh" install PREFIX="$HOME/.local"
  rm -rf "$tmp_ble"
  ok "ble.sh geïnstalleerd in ~/.local"
}

info "CLI-tools en shell-componenten controleren..."
install_cli_tools
install_blesh

info "Dotfiles koppelen vanuit $DOTFILES_DIR..."

link_item "$DOTFILES_DIR/.config/waybar" "$HOME/.config/waybar"
link_item "$DOTFILES_DIR/.config/hypr" "$HOME/.config/hypr"
link_item "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
link_item "$DOTFILES_DIR/.bash_aliases" "$HOME/.bash_aliases"
if [[ -f "$DOTFILES_DIR/.blerc" ]]; then
  link_item "$DOTFILES_DIR/.blerc" "$HOME/.blerc"
fi
link_item "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"

if [[ -f "$HOME/Projects/vfetch/vfetch.py" ]]; then
  chmod +x "$HOME/Projects/vfetch/vfetch.py"
  link_item "$HOME/Projects/vfetch/vfetch.py" "$LOCAL_BIN/vfetch"
elif [[ -f "$DOTFILES_DIR/vfetch.py" ]]; then
  chmod +x "$DOTFILES_DIR/vfetch.py"
  link_item "$DOTFILES_DIR/vfetch.py" "$LOCAL_BIN/vfetch"
else
  warn "Geen vfetch.py gevonden in ~/Projects/vfetch of $DOTFILES_DIR"
fi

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

if pgrep -x waybar >/dev/null 2>&1; then
  pkill -x waybar || true
  nohup waybar >/dev/null 2>&1 &
  ok "Waybar herstart"
fi

ok "install.sh voltooid."
EOF
chmod +x ~/Dotfiles/install.sh && ~/Dotfiles/install.sh
