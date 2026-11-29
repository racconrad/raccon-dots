-- Habits from the old dotfiles: display zoom, animations, game mode, move a whole workspace.
local mod = "SUPER"
local run = hl.dsp.exec_cmd

-- Zoom the display around the cursor; Shift+Z resets it.
local zoom = 1.0
local function set_zoom(value)
    zoom = math.max(1.0, math.min(5.0, value))
    hl.config({ cursor = { zoom_factor = zoom } })
end
hl.bind(mod .. " + SHIFT + mouse_down", function() set_zoom(zoom + 0.5) end)
hl.bind(mod .. " + SHIFT + mouse_up",   function() set_zoom(zoom - 0.5) end)
hl.bind(mod .. " + SHIFT + Z",          function() set_zoom(1.0) end)

hl.bind(mod .. " + SHIFT + A", run("~/.local/bin/raccon-tweak animations"))
hl.bind(mod .. " + ALT + G",   run("~/.local/bin/raccon-tweak game"))

-- Ctrl+1..9, Ctrl+0: send every window of this workspace to workspace 1..10.
for i = 1, 10 do
    hl.bind(mod .. " + CTRL + " .. (i % 10), run("~/.local/bin/raccon-move-all " .. i))
end
