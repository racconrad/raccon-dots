local mod = "SUPER"

-- Keys 1..9 are workspaces 1..9 and 0 is workspace 10; Shift sends the focused window there.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,   hl.dsp.window.move({ workspace = i }))
end

-- Z and X step through workspaces; Alt sends the window without following it.
hl.bind(mod .. " + Z",         hl.dsp.focus({ workspace = "-1" }))
hl.bind(mod .. " + X",         hl.dsp.focus({ workspace = "+1" }))
hl.bind(mod .. " + ALT + Z",   hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mod .. " + ALT + X",   hl.dsp.window.move({ workspace = "+1" }))

-- Tab steps through workspaces, Alt+Space jumps to the first empty one.
hl.bind(mod .. " + Tab",         hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(mod .. " + ALT + space", hl.dsp.focus({ workspace = "empty" }))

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
