-- Launchers and desktop actions.
local p = require("conf.programs")
local mod = "SUPER"
local run = hl.dsp.exec_cmd

hl.bind(mod .. " + Return",                  run(p.terminal))
hl.bind(mod .. " + E",                       run(p.files))
hl.bind(mod .. " + B",                       run(p.browser))
hl.bind(mod .. " + A",                       run(p.launcher))
-- Tapping Super alone opens the menu; Super combos do not (release bind on the modifier itself).
hl.bind(mod .. " + Super_L",                 run(p.launcher), { release = true })
hl.bind(mod .. " + SHIFT + Return",          run(p.launcher))
hl.bind(mod .. " + CTRL + Return",           run(p.search))
hl.bind(mod .. " + SHIFT + Escape",          run(p.terminal .. " -e btop"))
hl.bind(mod .. " + V",                       run("~/.local/bin/raccon-clip"))
hl.bind(mod .. " + N",                       run(p.notifications))
hl.bind(mod .. " + ALT + D",                 run("qs -c raccon ipc call extras focus"))
hl.bind(mod .. " + ALT + J",                 run("qs -c raccon ipc call extras toggle note"))
hl.bind(mod .. " + comma",                   run("qs -c raccon ipc call extras toggle workshop"))
-- Overview of every workspace and window; Tab itself cycles windows (windows.lua).
hl.bind(mod .. " + S",                       run("qs -c raccon ipc call raccon toggle overview"))
hl.bind(mod .. " + space",                   run("qs -c raccon ipc call raccon toggle overview"))
hl.bind(mod .. " + CTRL + Tab",              run("qs -c raccon ipc call raccon toggle overview"))
hl.bind(mod .. " + slash",                   run("qs -c raccon ipc call raccon openMenu 8"))
hl.bind(mod .. " + period",                  run("qs -c raccon ipc call raccon toggle emoji"))
hl.bind(mod .. " + CTRL + E",                run("qs -c raccon ipc call raccon toggle emoji"))
hl.bind(mod .. " + CTRL + K",                run("qs -c raccon ipc call raccon openMenu 8"))
hl.bind(mod .. " + CTRL + B",                run("qs -c raccon ipc call raccon toggle bar"))
hl.bind(mod .. " + CTRL + R",                run("hyprctl reload"))
hl.bind(mod .. " + ALT + P",                 run("~/.local/bin/raccon-profiles"))
hl.bind(mod .. " + ALT + N",                 run("~/.local/bin/raccon-nightlight toggle"))
hl.bind(mod .. " + P",                       run("~/.local/bin/raccon-float display"))
hl.bind(mod .. " + W",                       run("~/.local/bin/raccon-float wallpaper"))
hl.bind(mod .. " + ALT + W",                 run("qs -c raccon ipc call raccon toggle schemes"))
hl.bind(mod .. " + CTRL + T",                run("qs -c raccon ipc call raccon toggle schemes"))
hl.bind(mod .. " + CTRL + W",                run("~/.local/bin/raccon-float wallpaper"))
hl.bind(mod .. " + SHIFT + W",               run("~/.local/bin/wallpaper-pick --random"))

hl.bind(mod .. " + SHIFT + L",               run(p.lock))
-- Tries the Quickshell lock; the first successful unlock makes it the default for Super+Shift+L and the idle lock.
hl.bind(mod .. " + ALT + L",                 run("qs -c raccon ipc call raccon lock"))
hl.bind(mod .. " + CTRL + Q",                run(p.session))
hl.bind(mod .. " + L",                       run(p.session))

-- Utility screens and tools.
hl.bind(mod .. " + ALT + I",                 run("qs -c raccon ipc call extras toggle about"))
hl.bind(mod .. " + ALT + M",                 run("qs -c raccon ipc call extras toggle system"))
hl.bind(mod .. " + ALT + Y",                 run("qs -c raccon ipc call extras toggle lyrics"))
hl.bind(mod .. " + ALT + A",                 run("qs -c raccon ipc call extras ascii"))
hl.bind(mod .. " + ALT + V",                 run("~/.local/bin/raccon-stage"))
hl.bind(mod .. " + ALT + C",                 run("~/.local/bin/raccon-grab color"))
hl.bind(mod .. " + ALT + T",                 run("~/.local/bin/raccon-grab text"))
hl.bind(mod .. " + ALT + O",                 run("~/.local/bin/raccon-rotate next"))
hl.bind(mod .. " + ALT + K",                 run("~/.local/bin/raccon-osk toggle"))

-- Quick launcher in the middle of the screen.
hl.bind(mod .. " + SPACE",                   run("qs -c raccon ipc call raccon toggle launcher"))

-- Capture manager panel, quick area shot, full screen, and recording toggle.
hl.bind(mod .. " + SHIFT + S",               run("qs -c raccon ipc call raccon toggle capture"))
hl.bind(mod .. " + CTRL + S",                run(p.shot .. " shot area"))
hl.bind(mod .. " + ALT + S",                 run(p.shot .. " shot area"))
hl.bind(mod .. " + ALT + F",                 run(p.shot .. " shot screen"))
hl.bind("Print",                             run(p.shot .. " shot screen"))
hl.bind(mod .. " + Print",                   run(p.shot .. " rec toggle"))
hl.bind(mod .. " + CTRL + Print",            run(p.shot .. " rec pause-toggle"))
hl.bind(mod .. " + SHIFT + Print",           run(p.shot .. " folder"))
