#!/usr/bin/env bash
set -euo pipefail

sleep 2
flatpak run org.openrgb.OpenRGB --noautoconnect --profile "paars-cyaan" 2>/dev/null \
  || flatpak run org.openrgb.OpenRGB --profile "paars-cyaan"
