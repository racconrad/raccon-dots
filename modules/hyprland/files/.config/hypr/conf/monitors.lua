-- https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = "auto" })

-- Any other display that gets plugged in.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local function restore_projection()
    hl.exec_cmd("~/.local/bin/display-mode --restore; ~/.local/bin/raccon-rotate restore")
end

hl.on("hyprland.start", restore_projection)
hl.on("config.reloaded", restore_projection)
hl.on("monitor.added", restore_projection)
hl.on("monitor.removed", restore_projection)
