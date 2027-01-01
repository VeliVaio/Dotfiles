#!/usr/bin/env bash
set -u

flatpak_count=0
apt_count=0

if command -v flatpak >/dev/null 2>&1; then
  flatpak_out=$(timeout 8 flatpak remote-ls --updates --columns=application 2>/dev/null || true)
  if [ -n "$flatpak_out" ]; then
    flatpak_count=$(printf '%s\n' "$flatpak_out" | sed '/^$/d' | wc -l)
  fi
fi

if command -v apt >/dev/null 2>&1; then
  apt_out=$(apt list --upgradable 2>/dev/null | tail -n +2 || true)
  if [ -n "$apt_out" ]; then
    apt_count=$(printf '%s\n' "$apt_out" | sed '/^$/d' | wc -l)
  fi
fi

total=$((flatpak_count + apt_count))

if [ "$total" -gt 0 ]; then
  printf '{"text":"󰏖 %d","tooltip":"Flatpak: %d | APT: %d","class":"updates"}\n' \
    "$total" "$flatpak_count" "$apt_count"
else
  printf '{"text":"","tooltip":"Geen updates","class":"empty"}\n'
fi
