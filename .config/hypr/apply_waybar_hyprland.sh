#!/usr/bin/env bash
set -euo pipefail

mkdir -p ~/.config/waybar ~/.config/hypr
TS=$(date +%Y%m%d_%H%M%S)

for f in ~/.config/waybar/config.jsonc ~/.config/waybar/style.css ~/.config/hypr/hyprland.conf; do
    if [[ -f "$f" ]]; then
        cp "$f" "${f}.bak.${TS}"
    fi
done

cat << 'JSONC' > ~/.config/waybar/config.jsonc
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
        "on-click": "cosmic-term -e btop"
    }
}
JSONC

cat << 'CSS' > ~/.config/waybar/style.css
* {
    font-family: "JetBrainsMono Nerd Font", "JetBrainsMono NF", monospace;
    font-size: 13px;
}

window#waybar {
    background-color: #151515;
    color: #d0d0d0;
}

#custom-wofi,
#tray,
#bluetooth,
#network,
#pulseaudio,
#custom-btop {
    padding: 0 8px;
    color: #d0d0d0;
}

#custom-wofi:hover,
#custom-btop:hover {
    color: #29e1c7;
}

#workspaces button {
    padding: 0 6px;
    background: transparent;
    color: #d0d0d0;
    border: none;
}

#workspaces button.empty {
    color: #d0d0d0;
}

#workspaces button.occupied {
    color: #29e1c7;
}

#workspaces button.active {
    color: #29e1c7;
}
CSS

if [[ -f ~/.config/hypr/hyprland.conf ]]; then
    python3 - << 'PY'
from pathlib import Path
import re

conf_path = Path.home() / ".config/hypr/hyprland.conf"
text = conf_path.read_text(encoding="utf-8")

# Zorg dat general geen overschrijvende layout = dwindle onder layout = master heeft
def fix_general(match):
    block = match.group(0)
    lines = block.splitlines()
    new_lines = []
    seen_layout = False
    for line in lines:
        stripped = line.strip()
        if stripped.startswith("layout ="):
            if not seen_layout:
                indent = line[:len(line) - len(line.lstrip())]
                new_lines.append(f"{indent}layout = master")
                seen_layout = True
        else:
            new_lines.append(line)
    return "\n".join(new_lines)

text = re.sub(r"general\s*\{.*?\n\}", fix_general, text, count=1, flags=re.DOTALL)

# Vervang of vul master-blok aan zonder dubbele master-blokken
master_block = (
    "master {\n"
    "    orientation = center\n"
    "    mfact = 0.5\n"
    "    slave_count_for_center_master = 0\n"
    "    new_status = master\n"
    "}"
)
if re.search(r"^master\s*\{.*?\n\}", text, flags=re.MULTILINE | re.DOTALL):
    text = re.sub(r"^master\s*\{.*?\n\}", master_block, text, count=1, flags=re.MULTILINE | re.DOTALL)
    # Verwijder eventueel tweede losstaand master-blok verderop
    text = re.sub(r"\nmaster\s*\{\s*new_status = master\s*\n\}", "", text)

# Verwijder oude w[tv1]-regel indien aanwezig
text = re.sub(r"^\s*workspace\s*=\s*w\[tv1\].*\n?", "", text, flags=re.MULTILINE)

# Voeg floating windowrules voor waybar-acties toe onder WINDOWS AND WORKSPACES als ze nog niet bestaan
extra_rules = """
# Waybar floating popups (btop, bluetooth, network, audio)
windowrule {
    name = waybar-btop-float
    match:class = ^(cosmic-term)$
    match:title = .*btop.*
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

if "name = waybar-btop-float" not in text:
    marker = "##############################\n### WINDOWS AND WORKSPACES ###\n##############################"
    if marker in text:
        idx = text.index(marker) + len(marker)
        text = text[:idx] + "\n" + extra_rules.lstrip("\n") + text[idx:]
    else:
        text = text.rstrip() + "\n\n" + extra_rules.lstrip("\n")

conf_path.write_text(text, encoding="utf-8")
PY
fi

echo "Back-ups opgeslagen met stempel ${TS} en configs bijgewerkt."
