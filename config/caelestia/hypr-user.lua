-- User autostarts and settings for Caelestia Hyprland
local fn = require("utils.functions")

hl.on("hyprland.start", function()
    -- KDE Connect background daemon & tray indicator
    hl.exec_cmd("/usr/lib/kdeconnectd")
    hl.exec_cmd("kdeconnect-indicator")
end)

-- Graphical Cheatsheet Popup: Super + Slash & Super + F1
local create_bind = function(binds, action)
    if type(binds) == "string" then binds = { binds } end
    for _, b in ipairs(binds) do
        hl.bind(b, action)
    end
end

create_bind({ "SUPER + slash", "SUPER + F1" }, hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-cheatsheet"))

-- Vim-style Workspace Navigation & Window Moving:
-- Ctrl + Super + L / H: Workspace change (Go to Right / Left Workspace)
hl.bind("CTRL + SUPER + l", hl.dsp.focus({ workspace = "+1" }))
hl.bind("CTRL + SUPER + h", hl.dsp.focus({ workspace = "-1" }))

-- Alt + Super + L / H: Silent move window to Right / Left Workspace
hl.bind("SUPER + ALT + l", hl.dsp.window.move({ workspace = "+1", follow = false }))
hl.bind("SUPER + ALT + h", hl.dsp.window.move({ workspace = "-1", follow = false }))

-- Shift + Super + L / H: Move window with follow to Right / Left Workspace
hl.bind("SUPER + SHIFT + l", hl.dsp.window.move({ workspace = "+1", follow = true }))
hl.bind("SUPER + SHIFT + h", hl.dsp.window.move({ workspace = "-1", follow = true }))

-- Cycle ONLY through non-empty active workspaces (skips empty ones)
local function cycle_active_workspaces(step)
    local raw_ws = hl.get_workspaces()
    local non_empty = {}

    for _, ws in ipairs(raw_ws) do
        if ws.id and ws.id > 0 and ws.windows and ws.windows > 0 then
            table.insert(non_empty, ws.id)
        end
    end

    if #non_empty == 0 then return end
    if #non_empty == 1 then
        hl.dispatch(hl.dsp.focus({ workspace = non_empty[1] }))
        return
    end

    table.sort(non_empty)

    local mon = hl.get_active_monitor()
    local cur = (mon and mon.active_workspace and mon.active_workspace.id) or 1

    local cur_idx = 1
    for idx, id in ipairs(non_empty) do
        if id == cur then
            cur_idx = idx
            break
        end
    end

    local next_idx = ((cur_idx - 1 + step) % #non_empty + #non_empty) % #non_empty + 1
    hl.dispatch(hl.dsp.focus({ workspace = non_empty[next_idx] }))
end

hl.bind("SUPER + Tab", function() cycle_active_workspaces(1) end)
hl.bind("SUPER + SHIFT + Tab", function() cycle_active_workspaces(-1) end)

-- Desktop Peek Toggle (Super + D only, leaves Escape untouched for apps)
local saved_prev_ws = nil

local function toggle_desktop_peek()
    local mon = hl.get_active_monitor()
    local cur = mon and mon.active_workspace and mon.active_workspace.id

    if cur == 99 then
        local target = saved_prev_ws or 1
        saved_prev_ws = nil
        hl.dispatch(hl.dsp.focus({ workspace = target }))
    else
        saved_prev_ws = cur or 1
        hl.dispatch(hl.dsp.focus({ workspace = 99 }))
    end
end

hl.bind("SUPER + d", toggle_desktop_peek)

-- Vim-style Directional Focus (Super + H/J/K/L)
hl.bind("SUPER + h", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + l", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + k", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + j", hl.dsp.focus({ direction = "down" }))

-- Vim-style Window Swapping (Super + Ctrl + Alt + H/J/K/L)
hl.bind("SUPER + CTRL + ALT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + CTRL + ALT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + ALT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + ALT + j", hl.dsp.window.move({ direction = "down" }))

-- Crisp rendering for fractional scaling
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    misc = {
        font_family = "Sans",
    }
})

-- Application Scaling: Scale apps to 1.2 while keeping panels at 1.0
hl.set_env("QT_SCALE_FACTOR", "1.2")
hl.set_env("GDK_SCALE", "1")
hl.set_env("GDK_DPI_SCALE", "1.2")
hl.set_env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
