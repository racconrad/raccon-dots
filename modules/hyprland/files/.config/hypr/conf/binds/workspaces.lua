local mod = "SUPER"

for i = 1, 9 do
    hl.bind(mod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + ALT + " .. i,     hl.dsp.window.move({ workspace = i }))
end

-- Z and X step through workspaces; Shift sends the window without following it.
hl.bind(mod .. " + Z",         hl.dsp.focus({ workspace = "-1" }))
hl.bind(mod .. " + X",         hl.dsp.focus({ workspace = "+1" }))
hl.bind(mod .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "+1" }))

-- Send the focused window to the previous or next workspace and follow it.
for key, step in pairs({ Left = "-1", Right = "+1" }) do
    hl.bind(mod .. " + CTRL + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = step }))
        hl.dispatch(hl.dsp.focus({ workspace = step }))
    end)
end

-- Show the desktop: park this workspace's windows, press again to bring them back.
hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd("~/.local/bin/raccon-show-desktop"))

hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("scratch"))
hl.bind(mod .. " + ALT + S",   hl.dsp.window.move({ workspace = "special:scratch" }))

hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
