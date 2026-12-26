#!/usr/bin/env bash
set -euo pipefail

# Lees de huidige fullscreenClient-status van het actieve venster (0 = normaal, 2 = fullscreen)
state=$(hyprctl activewindow -j | jq -r '.fullscreenClient // 0')

if [ "$state" -eq 2 ]; then
  # Terug naar normaal binnen hetzelfde vak
  wtype -k F11
  sleep 0.05
  hyprctl dispatch fullscreenstate 0 0
else
  # Eerst vastzetten in eigen tegel (0 2), daarna app triggeren met F11
  hyprctl dispatch fullscreenstate 0 2
  sleep 0.05
  wtype -k F11
fi
