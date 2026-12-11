#!/usr/bin/env bash
set -euo pipefail

WAYBAR_CFG="$HOME/.config/waybar/config.jsonc"
HYPR_CFG="$HOME/.config/hypr/hyprland.conf"
TS=$(date +%Y%m%d_%H%M%S)

mkdir -p "$HOME/.config/waybar" "$HOME/.config/hypr"

for f in "$WAYBAR_CFG" "$HYPR_CFG"; do
    if [[ -f "$f" ]]; then
        cp "$f" "${f}.bak.${TS}"
    fi
done

if [[ ! -f "$WAYBAR_CFG" ]]; then
    cat << 'JSONC' > "$WAYBAR_CFG"
{
    "layer": "top",
    "position": "top",
    "margin-left": 960,
    "margin-right": 960,
    "spacing": 8,

    "modules-left": ["custom/wofi"],
    "modules-center": ["hyprland/workspaces"],
    "modules-right": ["tray", "bluetooth", "network", "pulseaudio", "custom/btop"],

    "custom/wofi": {
        "format": "󰍜",
        "tooltip": false,
        "on-click": "pkill wofi || wofi --show drun"
    },

    "hyprland/workspaces": {
        "persistent-workspaces": {
            "*": 5
        },
        "format": "{icon}",
        "format-icons": {
            "active": "●",
            "occupied": "○",
            "empty": "○",
            "default": "○"
        },
        "on-click": "activate"
    },

    "tray": {
        "icon-size": 16,
        "spacing": 10
    },

    "bluetooth": {
        "format": "󰂯",
        "format-connected": "󰂯 {device_alias}",
        "format-disabled": "󰂲",
        "on-click": "blueman-manager"
    },

    "network": {
        "format-ethernet": "󰈀",
        "format-wifi": "󰤨",
        "format-disconnected": "󰤭",
        "on-click": "nm-connection-editor"
    },

    "pulseaudio": {
        "format": "󰕾 {volume}%",
        "format-muted": "󰝟 mute",
        "on-click": "pavucontrol"
    },

    "custom/btop": {
        "format": "󰓅",
        "tooltip": "Open btop",
        "on-click": "cosmic-term -e sh -c 'printf \"\\033]0;btop-float\\007\"; exec btop'"
    }
}
JSONC
else
    python3 - << 'PY'
import json
import re
from pathlib import Path

cfg_path = Path.home() / ".config/waybar/config.jsonc"
raw = cfg_path.read_text(encoding="utf-8")

# Verwijder // comments voor veilig JSON-parsen
no_comments = re.sub(r"(?m)^\s*//.*$", "", raw)
data = json.loads(no_comments)

data["custom/btop"] = {
    "format": "󰓅",
    "tooltip": "Open btop",
    "on-click": "cosmic-term -e sh -c 'printf \"\\033]0;btop-float\\007\"; exec btop'"
}

cfg_path.write_text(json.dumps(data, indent=4, ensure_ascii=False) + "\n", encoding="utf-8")
PY
fi

if [[ -f "$HYPR_CFG" ]]; then
    python3 - << 'PY'
from pathlib import Path
import re

hypr_path = Path.home() / ".config/hypr/hyprland.conf"
text = hypr_path.read_text(encoding="utf-8")

rules = """# Waybar floating popups
windowrule {
    name = waybar-btop-float
    match:class = ^(com\\.system76\\.CosmicTerm)$
    match:title = ^(btop-float)$
    float = yes
    center = yes
    size = 1200 700
}

windowrule {
    name = waybar-blueman-float
    match:class = ^(blueman-manager)$
    float = yes
    center = yes
}

windowrule {
    name = waybar-nm-editor-float
    match:class = ^(nm-connection-editor)$
    float = yes
    center = yes
}

windowrule {
    name = waybar-pavucontrol-float
    match:class = ^(org\\.pulseaudio\\.pavucontrol)$
    float = yes
    center = yes
}
"""

# Verwijder eerdere waybar-* windowrule-blokken indien aanwezig
text = re.sub(
    r"(?ms)^# Waybar floating popups\n(?:windowrule\s*\{\s*name\s*=\s*waybar-[^\n]+\n.*?\n\}\n?)+",
    "",
    text,
)

marker = "##############################\n### WINDOWS AND WORKSPACES ###\n##############################"
if marker in text:
    idx = text.index(marker) + len(marker)
    text = text[:idx] + "\n" + rules + text[idx:]
else:
    text = text.rstrip() + "\n\n" + rules

hypr_path.write_text(text, encoding="utf-8")
PY
fi

echo "Klaar. Back-ups opgeslagen met stempel ${TS}."
echo "Herlaad nu met: hyprctl reload && hyprctl configerrors && killall waybar 2>/dev/null; waybar &"
