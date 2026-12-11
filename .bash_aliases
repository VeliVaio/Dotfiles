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

# Automatisch ssh-agent starten en sleutel 0610 laden
if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" > /dev/null
fi
ssh-add -l 2>/dev/null | grep -q "0610" || ssh-add ~/.ssh/0610 2>/dev/null

alias df-cd='cd ~/Dotfiles'
alias df-status='git -C ~/Dotfiles status'
alias df-diff='git -C ~/Dotfiles diff'

# Hergebruik dezelfde ssh-agent over alle terminals
SSH_ENV="$HOME/.ssh/agent.env"
if [ -f "$SSH_ENV" ]; then
    . "$SSH_ENV" > /dev/null
fi
if ! ssh-add -l 2>/dev/null | grep -q "0610"; then
    ssh-agent -s > "$SSH_ENV"
    chmod 600 "$SSH_ENV"
    . "$SSH_ENV" > /dev/null
    ssh-add ~/.ssh/0610
fi

# Hergebruik dezelfde ssh-agent over alle terminals
SSH_ENV="$HOME/.ssh/agent.env"
if [ -f "$SSH_ENV" ]; then
    . "$SSH_ENV" > /dev/null
fi
if ! ssh-add -l 2>/dev/null | grep -q "0610"; then
    ssh-agent -s > "$SSH_ENV"
    chmod 600 "$SSH_ENV"
    . "$SSH_ENV" > /dev/null
    ssh-add ~/.ssh/0610
fi
