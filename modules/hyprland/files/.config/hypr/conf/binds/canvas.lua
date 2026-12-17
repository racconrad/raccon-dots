-- hypr-canvas: infinite canvas over floating windows (daemon starts in autostart.lua).
local mod = "SUPER"
local bin = "~/.local/bin/raccon-canvas"
local function canvas(args) return hl.dsp.exec_cmd(bin .. " " .. args) end

hl.bind(mod .. " + C",         canvas("center"))
-- Canvas off or on for the focused workspace (off: its windows tile).
hl.bind(mod .. " + SHIFT + T", canvas("toggle"))
hl.bind(mod .. " + R",         canvas("home"))
hl.bind(mod .. " + BackSpace", canvas("back"))
hl.bind(mod .. " + CTRL + ALT + A", canvas("snap"))
hl.bind(mod .. " + CTRL + ALT + R", canvas("tidy row"))
hl.bind(mod .. " + CTRL + ALT + C", canvas("tidy column"))
hl.bind(mod .. " + CTRL + ALT + G", canvas("tidy grid"))

-- Same arrows in canvas and tiled mode: plain focus, Alt swap, Shift resize, Ctrl pan, Alt+Shift move.
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    local d = ({ left = { -100, 0 }, right = { 100, 0 }, up = { 0, -100 }, down = { 0, 100 } })[dir]
    hl.bind(mod .. " + " .. dir,                canvas("look " .. dir))
    hl.bind(mod .. " + ALT + " .. dir,          canvas("swap " .. dir))
    hl.bind(mod .. " + SHIFT + " .. dir,        hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
    hl.bind(mod .. " + CTRL + " .. dir,         canvas("pan " .. dir),  { repeating = true })
    hl.bind(mod .. " + ALT + SHIFT + " .. dir,  canvas("move " .. dir), { repeating = true })
end

-- Drag the empty desktop (Super+Alt+left button) or push the canvas with a dragged window (Super+left button).
-- Window drag itself stays Hyprland's own (windows.lua); these binds only pass the event along.
hl.bind(mod .. " + ALT + mouse:272", canvas("drag-start pan"),  { non_consuming = true })
hl.bind(mod .. " + ALT + mouse:272", canvas("drag-end"),        { release = true, non_consuming = true })
hl.bind(mod .. " + mouse:272",       canvas("drag-start edge"), { non_consuming = true })
hl.bind(mod .. " + mouse:272",       canvas("drag-end"),        { release = true, non_consuming = true })

-- Natural scroll: content follows the fingers, so the camera pans against the scroll direction
-- (scroll events are already inverted by libinput when natural_scroll is on).
for _, ev in ipairs({ { "mouse_up", "up" }, { "mouse_down", "down" }, { "mouse_left", "left" }, { "mouse_right", "right" } }) do
    hl.bind(mod .. " + ALT + " .. ev[1], canvas("pan " .. ev[2] .. " 80"))
end

-- Zoom needs the hypr-canvas plugin (hl.plugin.canvas); without it the daemon reports an error and pan/move keep working.
hl.bind(mod .. " + equal", canvas("zoom in"))
hl.bind(mod .. " + minus", canvas("zoom out"))
hl.bind(mod .. " + ALT + 0",  canvas("zoom reset"))

-- Camera marks: Super+Alt+1..9 return to a saved position, Super+Alt+Shift+1..9 save the current one.
for i = 1, 9 do
    hl.bind(mod .. " + ALT + " .. i,           canvas("jump " .. i))
    hl.bind(mod .. " + ALT + SHIFT + " .. i,   canvas("mark " .. i))
end

-- Ctrl+Super+scroll zooms (Super+scroll is the workspace switch, Super+Alt+scroll the pan).
hl.bind(mod .. " + CTRL + mouse_up",   canvas("zoom in"))
hl.bind(mod .. " + CTRL + mouse_down", canvas("zoom out"))

-- Super + two-finger pinch on the touchpad. Plain pinch stays with the apps (browsers, maps).
hl.gesture({ fingers = 2, direction = "pinchout", mods = "SUPER", action = function() hl.dispatch(canvas("zoom in")) end })
hl.gesture({ fingers = 2, direction = "pinchin",  mods = "SUPER", action = function() hl.dispatch(canvas("zoom out")) end })
