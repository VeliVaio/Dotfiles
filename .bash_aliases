alias v='nvim'
alias hcnf='v ~/.config/hypr/hyprland.conf'
alias hccnf='v ~/.config/hypr/myColors.conf'
alias wcnf='v ~/.config/waybar/config.jsonc'
alias wccnf='v ~/.config/waybar/style.css'

df-link() {
  local target="$1"
  [ -z "$target" ] && echo "Gebruik: df-link ~/.config/map_of_bestand" && return 1
  local abs_target
  abs_target="$(realpath -m "$target")"
  local rel_path="${abs_target#$HOME/}"
  local dest="$HOME/Dotfiles/$rel_path"

  mkdir -p "$(dirname "$dest")"
  if [ -e "$abs_target" ] && [ ! -L "$abs_target" ]; then
    mv "$abs_target" "$dest"
  fi
  ln -sfn "$dest" "$abs_target"
  echo "Gekoppeld: $abs_target -> $dest"
}

df-push() {
  git -C "$HOME/Dotfiles" add -A && \
  git -C "$HOME/Dotfiles" commit -m "${1:-update dotfiles $(date '+%Y-%m-%d %H:%M')}" && \
  git -C "$HOME/Dotfiles" push
}

df-pull() {
  git -C "$HOME/Dotfiles" pull --rebase --autostash
}
