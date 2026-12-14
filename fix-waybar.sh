#!/usr/bin/env bash
set -e

echo "1. Waybar systemd user service uitschakelen..."
systemctl --user disable --now waybar.service 2>/dev/null || true

echo "2. Waybar bestanden verplaatsen en symlinken naar ~/Dotfiles..."
mkdir -p ~/Dotfiles/waybar ~/.config/waybar

for file in config.jsonc style.css; do
  if [ -f ~/.config/waybar/$file ] && [ ! -L ~/.config/waybar/$file ]; then
    mv ~/.config/waybar/$file ~/Dotfiles/waybar/$file
  fi
  if [ -f ~/Dotfiles/waybar/$file ]; then
    ln -sf ~/Dotfiles/waybar/$file ~/.config/waybar/$file
  fi
done

echo "3. Controleren of Hyprland Waybar zelf opstart..."
HYPR_CONF=~/.config/hypr/hyprland.conf
if [ -f "$HYPR_CONF" ]; then
  if ! grep -q "exec-once.*waybar" "$HYPR_CONF"; then
    echo -e "\n# Start Waybar alleen in Hyprland\nexec-once = waybar" >> "$HYPR_CONF"
    echo "   -> 'exec-once = waybar' toegevoegd aan hyprland.conf"
  else
    echo "   -> 'exec-once = waybar' stond al in hyprland.conf"
  fi
fi

echo "4. Wijzigingen committen en pushen naar Git..."
cd ~/Dotfiles
git add .
if ! git diff --cached --quiet; then
  git commit -m "Fix waybar symlinks en Hyprland-only autostart"
  git push
  echo "   -> Gepusht naar Git!"
else
  echo "   -> Geen nieuwe Git-wijzigingen om te pushen."
fi

echo "5. Waybar opnieuw starten in huidige Hyprland-sessie..."
nohup waybar >/dev/null 2>&1 & disown
echo "Klaar!"
