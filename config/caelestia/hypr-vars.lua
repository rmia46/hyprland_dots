-- User variable overrides for Caelestia Hyprland
return {
    -- Default applications
    fileExplorer        = "dolphin",

    -- Keybind overrides
    kbTerminal          = { "SUPER + T", "SUPER + Return" },
    kbFileExplorer      = "SUPER + E",
    kbLock              = { "SUPER + Escape", "CTRL + ALT + l" },
    kbRestoreLock       = "CTRL + ALT + Escape",
    kbShowPanels        = "SUPER + ALT + p",
    kbCommunicationWs   = "", -- Overridden in hypr-user.lua to toggle workspace only
    kbSystemMonitorWs   = { "CTRL + SHIFT + Escape", "CTRL + SHIFT + KP_Delete", "CTRL + SHIFT + KP_Decimal" },
    kbScreenshot        = { "Print", "SUPER + F11" },
    kbScreenshotFreeze  = { "SUPER + SHIFT + S", "SUPER + SHIFT + F11" },
    kbWindowDecreaseWidth  = "SUPER + Minus",
    kbWindowIncreaseWidth  = "SUPER + Equal",
    kbWindowDecreaseHeight = "SUPER + SHIFT + Minus",
    kbWindowIncreaseHeight = "SUPER + SHIFT + Equal",

    -- Minimal gaps across all windows and edges
    workspaceGaps       = 10,
    windowGapsIn        = 3,
    windowGapsOut       = 4,
    singleWindowGapsOut = 6,

    -- Cursor theme
    cursorTheme         = "Bibata-Modern-Classic",
    cursorSize          = 24,
}
