-- Steam Window Rules: Keep Steam on normal workspaces, prevent it from entering special workspaces
hl.window_rule({ match = { class = "^(steam|steamwebhelper)$" }, workspace = "unset" })

-- Screen Share Picker (Float & Pin dialog above Discord)
hl.window_rule({ match = { class = "hyprland-share-picker" }, float = true, pin = true, center = true })

-- Gromit-MPX Screen Annotation Overlay Rules
hl.window_rule({
    match = { class = "[Gg]romit-mpx" },
    float = true,
    pin = true,
    no_blur = true,
    no_shadow = true,
    no_anim = true,
    opaque = true,
    opacity = "1.0 override 1.0 override",
})

-- Sleep / Suspend Keybinding: Super + Shift + Z
hl.bind("SUPER + SHIFT + z", hl.dsp.exec_cmd("systemctl suspend"))

-- User autostarts and settings for Caelestia Hyprland
local fn = require("utils.functions")

hl.on("hyprland.start", function()
    -- KDE Connect background daemon & tray indicator
    hl.exec_cmd("/usr/lib/kdeconnectd")
    hl.exec_cmd("kdeconnect-indicator")
    -- Walker Spotlight daemon
    hl.exec_cmd("walker --gapplication-service")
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

-- Shift + Super + L / H: Move window with follow to Right / Left Workspace
hl.bind("SUPER + SHIFT + l", hl.dsp.window.move({ workspace = "+1", follow = true }))
hl.bind("SUPER + SHIFT + h", hl.dsp.window.move({ workspace = "-1", follow = true }))

-- Super + Alt + Arrow Keys: Silent move window to Right / Left Workspace
hl.bind("SUPER + ALT + Right", hl.dsp.window.move({ workspace = "+1", follow = false }))
hl.bind("SUPER + ALT + Left", hl.dsp.window.move({ workspace = "-1", follow = false }))

-- Modern MRU Workspace Cycling (Super + Tab / Super + Shift + Tab)
-- Pressing once toggles between the last 2 workspaces; repeated presses cycle through older ones
local cycle_session = {
    active = false,
    last_press = 0,
    index = 1,
    order = {},
}

local function get_uptime()
    local f = io.open("/proc/uptime", "r")
    if not f then return os.time() end
    local val = f:read("*number")
    f:close()
    return val or os.time()
end

local function read_mru_history()
    local xdg = os.getenv("XDG_RUNTIME_DIR") or "/run/user/1000"
    local f = io.open(xdg .. "/hypr-workspace-mru", "r")
    if not f then return {} end
    local list = {}
    for line in f:lines() do
        local id = tonumber(line)
        if id and id > 0 and id ~= 99 then
            table.insert(list, id)
        end
    end
    f:close()
    return list
end

local function cycle_active_workspaces(step)
    local raw_ws = hl.get_workspaces()
    local non_empty = {}

    for _, ws in ipairs(raw_ws) do
        if ws.id and ws.id > 0 and ws.id ~= 99 and ws.windows and ws.windows > 0 then
            table.insert(non_empty, ws.id)
        end
    end

    if #non_empty == 0 then return end
    if #non_empty == 1 then
        hl.dispatch(hl.dsp.focus({ workspace = non_empty[1] }))
        return
    end

    local now = get_uptime()
    local timeout = 1.0

    if not cycle_session.active or (now - cycle_session.last_press > timeout) then
        -- Start new cycling session from MRU history
        local raw_mru = read_mru_history()
        local mon = hl.get_active_monitor()
        local cur = (mon and mon.active_workspace and mon.active_workspace.id) or 1

        local order = {}
        local seen = {}

        -- Ensure current workspace is first in MRU order
        table.insert(order, cur)
        seen[cur] = true

        for _, id in ipairs(raw_mru) do
            for _, ne_id in ipairs(non_empty) do
                if id == ne_id and not seen[id] then
                    table.insert(order, id)
                    seen[id] = true
                    break
                end
            end
        end

        for _, ne_id in ipairs(non_empty) do
            if not seen[ne_id] then
                table.insert(order, ne_id)
                seen[ne_id] = true
            end
        end

        cycle_session.active = true
        cycle_session.order = order
        -- Single press targets index 2 (the most recently used previous workspace)
        cycle_session.index = 2
    else
        -- Continued quick presses: advance through older workspaces
        local n = #cycle_session.order
        cycle_session.index = ((cycle_session.index - 1 + step) % n + n) % n + 1
    end

    cycle_session.last_press = now
    local target = cycle_session.order[cycle_session.index]
    if target then
        hl.dispatch(hl.dsp.focus({ workspace = target }))
    end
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

-- Vim-style Window Swapping / Moving in Current Workspace (Super + Alt + H/J/K/L)
hl.bind("SUPER + ALT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + ALT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + ALT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + ALT + j", hl.dsp.window.move({ direction = "down" }))

-- Fast and robust screenshot keybindings
local screenshot_bin = os.getenv("HOME") .. "/.local/bin/take-screenshot"
create_bind({ "Print", "SUPER + backslash", "SUPER + F11" }, hl.dsp.exec_cmd(screenshot_bin .. " full"))
create_bind({ "SUPER + SHIFT + backslash", "SUPER + SHIFT + s", "SUPER + SHIFT + F11" }, hl.dsp.exec_cmd(screenshot_bin .. " region"))

-- Display Refresh Rate GUI Menu (Super + Shift + R)
create_bind("SUPER + SHIFT + r", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/hypr-refresh-menu"))

-- Gromit-MPX On-Screen Annotation Keybindings
local gromit_bin = os.getenv("HOME") .. "/.local/bin/gromit-toggle"
create_bind({ "F9", "SUPER + ALT + g" }, hl.dsp.exec_cmd(gromit_bin .. " toggle"))
hl.bind("SHIFT + F9", hl.dsp.exec_cmd(gromit_bin .. " clear"))
hl.bind("F8", hl.dsp.exec_cmd(gromit_bin .. " undo"))
hl.bind("SHIFT + F8", hl.dsp.exec_cmd(gromit_bin .. " redo"))
hl.bind("ALT + F9", hl.dsp.exec_cmd(gromit_bin .. " quit"))

-- Walker Spotlight Runner (Alt + Space)
create_bind("ALT + space", hl.dsp.exec_cmd("walker"))
hl.layer_rule({ match = { namespace = "walker" }, animation = "popin 85%", blur = true })

-- Communication Workspace Toggle (Super + C): open/close special:communication without launching apps
hl.bind("SUPER + C", hl.dsp.workspace.toggle_special("communication"))

-- Crisp rendering for fractional scaling
hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
    misc = {
        font_family = "Sans",
    }
})

-- Application Scaling: Native 1:1 pixel mapping (crisp text & UI)
hl.env("QT_SCALE_FACTOR", "1.0")
hl.env("GDK_SCALE", "1")
hl.env("GDK_DPI_SCALE", "1.0")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Cursor Theme
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "24")

