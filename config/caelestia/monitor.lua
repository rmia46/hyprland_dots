local ac_online = io.open("/sys/class/power_supply/ACAD/online")
local is_plugged = true
if ac_online then
    local val = ac_online:read("*a")
    ac_online:close()
    if val and string.find(val, "0") then
        is_plugged = false
    end
end

local refresh = is_plugged and "165" or "60"

hl.monitor({
    output   = "eDP-2",
    mode     = "1920x1200@" .. refresh,
    position = "0x0",
    scale    = 1.25,
})
