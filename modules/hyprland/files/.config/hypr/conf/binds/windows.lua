-- Window actions. Arrow-key focus, move, resize and pan live in canvas.lua.
local mod = "SUPER"

hl.bind(mod .. " + Q",      hl.dsp.window.close())
hl.bind(mod .. " + Delete", hl.dsp.exit())
hl.bind(mod .. " + T",      hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mod .. " + M",      hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + K",      hl.dsp.layout("swapsplit"))
hl.bind(mod .. " + G",      hl.dsp.group.toggle())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd("hyprctl activewindow -j | jq -r .pid | xargs -r kill"))
hl.bind(mod .. " + CTRL + P", hl.dsp.window.pseudo())

-- Pin keeps a floating window on top and on every workspace.
hl.bind(mod .. " + SHIFT + P", hl.dsp.window.pin())
hl.bind(mod .. " + SHIFT + O", hl.dsp.window.pin())

-- Hyprland has no minimize: Shift+H parks the window, H shows the parked ones.
hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ workspace = "special:hidden" }))
hl.bind(mod .. " + H",         hl.dsp.workspace.toggle_special("hidden"))

-- Alt+Tab cycles the windows of the workspace (Super+Tab steps workspaces).
hl.bind("ALT + Tab",             hl.dsp.window.cycle_next())
hl.bind("ALT + SHIFT + Tab",     hl.dsp.window.cycle_next({ next = false }))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
