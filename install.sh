#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Deploying Hyprland & Caelestia user configuration layer..."

mkdir -p "$HOME/.config/caelestia"
mkdir -p "$HOME/.local/bin"

# Symlink or copy custom configs
cp -rv "$REPO_DIR/config/caelestia/"* "$HOME/.config/caelestia/"
cp -v "$REPO_DIR/local/bin/hypr-cheatsheet" "$HOME/.local/bin/"
chmod +x "$HOME/.local/bin/hypr-cheatsheet"

echo "==> Reloading Hyprland configuration..."
if command -v hyprctl &>/dev/null; then
    hyprctl reload || true
fi

echo "==> Done! Your custom overlays are in place."
