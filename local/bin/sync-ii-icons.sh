#!/usr/bin/env bash
set -euo pipefail

SCHEME="$HOME/.local/state/caelestia/scheme.json"
IIPACK="$HOME/.local/share/ii-icon-pack/scripts/iipack.py"

apply_colors() {
  [[ -f "$SCHEME" ]] || return 0
  local plate glyph wall
  plate="#$(jq -r '.colours.primaryContainer' "$SCHEME")"
  glyph="#$(jq -r '.colours.onPrimaryContainer' "$SCHEME")"

  python3 "$IIPACK" apply --plate-color "$plate" --glyph-color "$glyph" >/dev/null

  if [[ -f "$HOME/.local/state/caelestia/wallpaper/path.txt" ]]; then
    wall="$(cat "$HOME/.local/state/caelestia/wallpaper/path.txt")"
    if [[ -n "$wall" && -f "$wall" ]]; then
      gsettings set org.gnome.desktop.background picture-uri "file://$wall" >/dev/null 2>&1 || true
      gsettings set org.gnome.desktop.background picture-uri-dark "file://$wall" >/dev/null 2>&1 || true
    fi
  fi
}

apply_colors

if command -v inotifywait >/dev/null 2>&1; then
  while inotifywait -q -e close_write,moved_to "$SCHEME" >/dev/null 2>&1; do
    apply_colors
  done
fi
