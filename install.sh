#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Deploying Hyprland & Caelestia user configuration layer..."

# 1. Directories
mkdir -p "$HOME/.config/caelestia"
mkdir -p "$HOME/.config/fish/functions"
mkdir -p "$HOME/.config/gtk-3.0"
mkdir -p "$HOME/.config/gtk-4.0"
mkdir -p "$HOME/.config/systemd/user"
mkdir -p "$HOME/.config/xdg-desktop-portal"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.icons/default"
mkdir -p "$HOME/.local/share/icons/default"

# 2. Caelestia Configs
echo "--> Installing Caelestia shell configs..."
cp -rv "$REPO_DIR/config/caelestia/"* "$HOME/.config/caelestia/"
if [ -d "$REPO_DIR/config/quickshell" ]; then
    mkdir -p "$HOME/.config/quickshell"
    cp -rv "$REPO_DIR/config/quickshell/"* "$HOME/.config/quickshell/"
fi

# 2b. Desktop Portal & Vesktop Flags
echo "--> Installing portal configurations and Vesktop flags..."
if [ -d "$REPO_DIR/config/xdg-desktop-portal" ]; then
    cp -rv "$REPO_DIR/config/xdg-desktop-portal/"* "$HOME/.config/xdg-desktop-portal/"
fi
if [ -f "$REPO_DIR/config/vesktop-flags.conf" ]; then
    cp -v "$REPO_DIR/config/vesktop-flags.conf" "$HOME/.config/vesktop-flags.conf"
fi

# 2c. Foot Terminal Config
echo "--> Installing foot terminal config..."
if [ -d "$REPO_DIR/config/foot" ]; then
    mkdir -p "$HOME/.config/foot"
    cp -rv "$REPO_DIR/config/foot/"* "$HOME/.config/foot/"
fi

# 2c2. Live Activity Overlay
echo "--> Installing live-activity overlay..."
if [ -d "$REPO_DIR/config/live-activity" ]; then
    mkdir -p "$HOME/.config/live-activity"
    cp -rv "$REPO_DIR/config/live-activity/"* "$HOME/.config/live-activity/"
fi

# 2d. DBus User Services
echo "--> Installing custom DBus services..."
if [ -d "$REPO_DIR/local/share/dbus-1/services" ]; then
    mkdir -p "$HOME/.local/share/dbus-1/services"
    cp -rv "$REPO_DIR/local/share/dbus-1/services/"* "$HOME/.local/share/dbus-1/services/"
fi

# 3. Binaries and Scripts
echo "--> Installing scripts into ~/.local/bin..."
if [ -d "$REPO_DIR/local/bin" ]; then
    cp -rv "$REPO_DIR/local/bin/"* "$HOME/.local/bin/"
    chmod +x "$HOME/.local/bin/"*
fi

# 4. Fish Shell Functions
echo "--> Installing fish functions..."
if [ -d "$REPO_DIR/config/fish/functions" ]; then
    cp -rv "$REPO_DIR/config/fish/functions/"* "$HOME/.config/fish/functions/"
fi

# 5. GTK Settings
echo "--> Setting up GTK 3 & 4 settings..."
[ -f "$REPO_DIR/config/gtk-3.0/settings.ini" ] && cp -v "$REPO_DIR/config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/"
[ -f "$REPO_DIR/config/gtk-4.0/settings.ini" ] && cp -v "$REPO_DIR/config/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/"

# 6. Default Cursor Config
echo "--> Setting default cursor fallback..."
if [ -f "$REPO_DIR/config/icons/default/index.theme" ]; then
    cp -v "$REPO_DIR/config/icons/default/index.theme" "$HOME/.icons/default/index.theme"
    cp -v "$REPO_DIR/config/icons/default/index.theme" "$HOME/.local/share/icons/default/index.theme"
fi

# 6b. MIME Associations
echo "--> Setting default application associations..."
if [ -f "$REPO_DIR/config/mimeapps.list" ]; then
    cp -v "$REPO_DIR/config/mimeapps.list" "$HOME/.config/mimeapps.list"
fi

# 7. Systemd User Services
echo "--> Installing and enabling systemd user services..."
if [ -d "$REPO_DIR/systemd/user" ]; then
    cp -rv "$REPO_DIR/systemd/user/"* "$HOME/.config/systemd/user/"
    systemctl --user daemon-reload || true
    systemctl --user enable --now power-profile-monitor.service 2>/dev/null || true
    systemctl --user enable --now hypr-workspace-history.service 2>/dev/null || true
    systemctl --user enable --now kdeconnect-share-watcher.service 2>/dev/null || true
    systemctl --user enable --now kuiserver-bridge.service 2>/dev/null || true
    systemctl --user enable --now live-activity.service 2>/dev/null || true
    systemctl --user enable --now firefox-theme-sync.path 2>/dev/null || true
fi

# 8. Reload Environment
echo "--> Reloading Hyprland & Caelestia..."
if command -v hyprctl &>/dev/null; then
    hyprctl reload || true
    hyprctl setcursor Bibata-Modern-Classic 24 || true
fi

if command -v caelestia &>/dev/null; then
    caelestia shell -r -d || true
fi

echo "==> Installation complete! All your personal configs and daemons are active."
