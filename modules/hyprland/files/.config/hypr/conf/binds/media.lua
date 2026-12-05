-- Volume and brightness go through raccon-osd so the on-screen indicator shows the new level.
local run  = hl.dsp.exec_cmd
local held = { locked = true, repeating = true }
local once = { locked = true }

hl.bind("XF86AudioRaiseVolume",  run("~/.local/bin/raccon-osd volume up"),       held)
hl.bind("XF86AudioLowerVolume",  run("~/.local/bin/raccon-osd volume down"),       held)
hl.bind("XF86AudioMute",         run("~/.local/bin/raccon-osd volume mute"), once)
hl.bind("XF86AudioMicMute",      run("~/.local/bin/raccon-osd mic mute"),  once)
hl.bind("XF86MonBrightnessUp",   run("~/.local/bin/raccon-osd brightness up"),          held)
hl.bind("XF86MonBrightnessDown", run("~/.local/bin/raccon-osd brightness down"),          held)

hl.bind("XF86AudioPlay",  run("playerctl play-pause"), once)
hl.bind("XF86AudioPause", run("playerctl play-pause"), once)
hl.bind("XF86AudioNext",  run("playerctl next"),       once)
hl.bind("XF86AudioPrev",  run("playerctl previous"),   once)

-- Hide or show the music pill in the bar.
hl.bind("SUPER + SHIFT + M", run("qs -c raccon ipc call raccon toggleMusicPill"), once)
