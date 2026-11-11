# Hyprland + Caelestia User Configuration Layer

This repository stores **only custom user overrides** on top of upstream **Caelestia Hyprland** on CachyOS / Arch Linux.

Upstream Caelestia manages core components in `~/.config/hypr/` and `/etc/xdg/quickshell/caelestia/`, while user customizations live isolated in `~/.config/caelestia/`. This design ensures updates to Caelestia never overwrite personal modifications.

---

## What is in this repository:

1. **`config/caelestia/hypr-user.lua`**:
   * Vim-style window directional focus (`Super + H/J/K/L`)
   * Vim-style relative workspace jumping (`Super + Alt + H/L`)
   * Vim-style relative workspace move (`Ctrl + Super + L/H` & silent `Super + Shift + L/H`)
   * Non-empty workspace cycling (`Super + Tab` & `Super + Shift + Tab`)
   * Desktop peek toggle (`Super + D` and `Esc` to restore)
   * KDE Connect daemon & indicator autostart
   * Interactive cheatsheet bind (`Super + /` & `Super + F1`)

2. **`config/caelestia/hypr-vars.lua`**:
   * Overridden keybindings (Terminal to `Super + Enter`, Lock screen to `Super + Esc`, Panels to `Super + Alt + K`)

3. **`config/caelestia/shell.json`**:
   * Panel 24-hour clock format setting

4. **`local/bin/hypr-cheatsheet`**:
   * Standalone fuzzel-based visual keybind lookup cheat sheet

---

## How to Deploy / Restore on a Fresh System:

1. Install upstream dependencies:
   ```bash
   paru -S quickshell-git caelestia-cli caelestia-shell
   caelestia install
   ```

2. Run the deployment script from this repository:
   ```bash
   ./install.sh
   ```
