-- User variable overrides for Caelestia Hyprland
return {
    -- Keybind overrides
    kbTerminal          = { "SUPER + T", "SUPER + Return" },
    kbLock              = { "SUPER + Escape", "CTRL + ALT + l" },
    kbRestoreLock       = "CTRL + ALT + Escape",
    kbShowPanels        = "SUPER + ALT + k",
    kbCommunicationWs   = "SUPER + ALT + d",

    -- Zero unnecessary outer gaps so windows use maximum space
    workspaceGaps       = 0,
    windowGapsIn        = 2,
    windowGapsOut       = 2,
    singleWindowGapsOut = 0,
}
