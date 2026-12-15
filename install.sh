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

  if [[ ! -e "$src" && ! -L "$src" ]]; then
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

move_to_dotfiles_and_link() {
  local home_file="$1"
  local repo_file="$DOTFILES_DIR/$2"

  if [[ -L "$home_file" ]]; then
    link_item "$repo_file" "$home_file"
    return 0
  fi

  if [[ -f "$home_file" && ! -e "$repo_file" ]]; then
    mkdir -p "$(dirname "$repo_file")"
    mv "$home_file" "$repo_file"
    warn "Verplaatst naar repo: $home_file -> $repo_file"
  fi

  if [[ -e "$repo_file" ]]; then
    link_item "$repo_file" "$home_file"
  fi
}

install_cli_tools() {
  local packages=(git curl wget unzip xz-utils gawk make fontconfig fzf bat ripgrep zoxide eza)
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

  if ! command -v starship >/dev/null 2>&1; then
    info "Starship installeren in $LOCAL_BIN..."
    curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$LOCAL_BIN"
    ok "Starship geïnstalleerd"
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

install_nerd_font() {
  local font_dir="$HOME/.local/share/fonts"
  if fc-list 2>/dev/null | grep -qi "JetBrainsMono Nerd Font"; then
    ok "JetBrainsMono Nerd Font al aanwezig"
    return 0
  fi

  info "JetBrainsMono Nerd Font installeren..."
  mkdir -p "$font_dir"
  local tmp_font
  tmp_font="$(mktemp -d)"
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" \
    -o "$tmp_font/JetBrainsMono.zip"
  unzip -qo "$tmp_font/JetBrainsMono.zip" -d "$font_dir"
  rm -rf "$tmp_font"
  fc-cache -f "$font_dir"
  ok "JetBrainsMono Nerd Font geïnstalleerd"
}

restore_system_configs() {
  if [[ -f "$DOTFILES_DIR/system/bluetooth/main.conf" ]]; then
    sudo mkdir -p /etc/bluetooth
    sudo cp -f "$DOTFILES_DIR/system/bluetooth/main.conf" /etc/bluetooth/main.conf
    ok "Bluetooth main.conf teruggezet naar /etc/bluetooth/main.conf"
  fi

  if [[ -d "$DOTFILES_DIR/system/greetd" ]]; then
    sudo mkdir -p /etc/greetd
    sudo cp -rf "$DOTFILES_DIR/system/greetd/." /etc/greetd/
    ok "greetd-loginconfiguratie teruggezet naar /etc/greetd/"
  fi
}

setup_systemd_user() {
  mkdir -p "$HOME/.config/systemd/user"
  ln -sfn /dev/null "$HOME/.config/systemd/user/waybar.service"
  ok "waybar.service gemaskeerd naar /dev/null"

  if [[ -d "$DOTFILES_DIR/.config/systemd/user" ]]; then
    for unit_path in "$DOTFILES_DIR/.config/systemd/user/"*; do
      [[ -e "$unit_path" || -L "$unit_path" ]] || continue
      local unit_name
      unit_name="$(basename "$unit_path")"
      [[ "$unit_name" == "waybar.service" ]] && continue
      link_item "$unit_path" "$HOME/.config/systemd/user/$unit_name"
    done
  fi

  if command -v systemctl >/dev/null 2>&1 && systemctl --user list-units >/dev/null 2>&1; then
    systemctl --user daemon-reload || true
    for unit in pipewire pipewire-pulse wireplumber hypridle hyprpaper mako; do
      if systemctl --user list-unit-files "${unit}.service" >/dev/null 2>&1; then
        systemctl --user enable "${unit}.service" >/dev/null 2>&1 || true
      fi
    done
    systemctl --user restart pipewire pipewire-pulse wireplumber 2>/dev/null || true
    ok "systemd user-units en PipeWire/WirePlumber bijgewerkt"
  else
    warn "Geen actieve systemd --user sessie gedetecteerd; units gekoppeld voor volgende login"
  fi
}

info "CLI-tools, Starship, Nerd Font en ble.sh controleren..."
install_cli_tools
install_nerd_font
install_blesh

info "Dotfiles en Git-configuratie koppelen vanuit $DOTFILES_DIR..."
move_to_dotfiles_and_link "$HOME/.gitconfig" ".gitconfig"
link_item "$DOTFILES_DIR/.bashrc" "$HOME/.bashrc"
link_item "$DOTFILES_DIR/.bash_aliases" "$HOME/.bash_aliases"
if [[ -f "$DOTFILES_DIR/.blerc" ]]; then
  link_item "$DOTFILES_DIR/.blerc" "$HOME/.blerc"
fi
link_item "$DOTFILES_DIR/wallpapers" "$HOME/Pictures/Wallpapers"
link_item "$DOTFILES_DIR/.local/share/icons" "$HOME/.local/share/icons"

for cfg in waybar hypr foot fuzzel cosmic pipewire wireplumber; do
  if [[ -d "$DOTFILES_DIR/.config/$cfg" ]]; then
    link_item "$DOTFILES_DIR/.config/$cfg" "$HOME/.config/$cfg"
  elif [[ -d "$DOTFILES_DIR/$cfg" ]]; then
    link_item "$DOTFILES_DIR/$cfg" "$HOME/.config/$cfg"
  fi
done

for single_cfg in mako nvim wofi; do
  if [[ -d "$DOTFILES_DIR/$single_cfg" ]]; then
    link_item "$DOTFILES_DIR/$single_cfg" "$HOME/.config/$single_cfg"
  fi
done

if [[ -d "$DOTFILES_DIR/.local/bin" ]]; then
  for script_path in "$DOTFILES_DIR/.local/bin/"*; do
    [[ -e "$script_path" ]] || continue
    chmod +x "$script_path" || true
    link_item "$script_path" "$LOCAL_BIN/$(basename "$script_path")"
  done
fi

if [[ ! -d "$HOME/Projects/vfetch" ]] && command -v git >/dev/null 2>&1; then
  mkdir -p "$HOME/Projects"
  git clone https://github.com/VeliVaio/vfetch.git "$HOME/Projects/vfetch" 2>/dev/null || true
fi

if [[ -f "$HOME/Projects/vfetch/vfetch.py" ]]; then
  chmod +x "$HOME/Projects/vfetch/vfetch.py"
  link_item "$HOME/Projects/vfetch/vfetch.py" "$LOCAL_BIN/vfetch"
elif [[ -f "$DOTFILES_DIR/vfetch.py" ]]; then
  chmod +x "$DOTFILES_DIR/vfetch.py"
  link_item "$DOTFILES_DIR/vfetch.py" "$LOCAL_BIN/vfetch"
else
  warn "Geen vfetch.py gevonden in ~/Projects/vfetch of $DOTFILES_DIR"
fi

restore_system_configs
setup_systemd_user

for cmd in hyprpaper cliphist gimp vial greetd; do
  if command -v "$cmd" >/dev/null 2>&1 || [[ -x "$LOCAL_BIN/$cmd" ]]; then
    ok "$cmd aanwezig"
  else
    warn "$cmd niet gevonden (installeer dit pakket indien nodig)"
  fi
done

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
