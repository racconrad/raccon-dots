local mod = "SUPER"

-- Keys 1..9 are workspaces 1..9 and 0 is workspace 10; Shift sends the focused window there.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

-- Z and X step through workspaces; Shift sends the window without following it.
hl.bind(mod .. " + Z",         hl.dsp.focus({ workspace = "-1" }))
hl.bind(mod .. " + X",         hl.dsp.focus({ workspace = "+1" }))
hl.bind(mod .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "+1" }))

-- Ctrl+Left/Right also step through workspaces; adding Shift carries the window along.
for key, step in pairs({ Left = "-1", Right = "+1" }) do
    hl.bind(mod .. " + CTRL + " .. key, hl.dsp.focus({ workspace = step }))
    hl.bind(mod .. " + CTRL + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = step }))
        hl.dispatch(hl.dsp.focus({ workspace = step }))
    end)
end

hl.bind(mod .. " + SHIFT + BackSpace", hl.dsp.focus({ workspace = "previous" }))

-- Show the desktop: park this workspace's windows, press again to bring them back.
hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd("~/.local/bin/raccon-show-desktop"))

-- Scratchpads: U and F6 share the first one, F7 and F8 are the others. Shift assigns the focused window.
local pads = { { "U", "scratch" }, { "F6", "scratch" }, { "F7", "pad2" }, { "F8", "pad3" } }
for _, pad in ipairs(pads) do
    hl.bind(mod .. " + " .. pad[1],             hl.dsp.workspace.toggle_special(pad[2]))
    hl.bind(mod .. " + SHIFT + " .. pad[1],     hl.dsp.window.move({ workspace = "special:" .. pad[2] }))
end

hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
