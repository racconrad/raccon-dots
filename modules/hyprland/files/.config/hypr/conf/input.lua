-- https://wiki.hypr.land/configuring/core/config-options/#input
-- The keyboard layout follows the system (installer or localectl); override it in custom.lua.
local keyboard = {}
for _, path in ipairs({ "/etc/default/keyboard", "/etc/vconsole.conf" }) do
    local file = io.open(path, "r")
    if file then
        for line in file:lines() do
            local key, value = line:match('^(XKB%u+)="?([^"]-)"?%s*$')
            if key then keyboard[key] = value end
        end
        file:close()
    end
end

hl.config({
    input = {
        kb_layout          = keyboard.XKBLAYOUT or "us",
        kb_variant         = keyboard.XKBVARIANT or "",
        kb_options         = keyboard.XKBOPTIONS or "",
        numlock_by_default = true,
        repeat_rate        = 40,
        repeat_delay       = 300,

        follow_mouse = 1,
        accel_profile = "flat",

        touchpad = {
            natural_scroll        = true,
            tap_to_click          = true,
            disable_while_typing  = true,
            clickfinger_behavior  = true,
        },
    },

    cursor = {
        inactive_timeout  = 5,
        hide_on_key_press = true,
        -- Focusing a window from the bar or the keyboard must not drag the pointer onto it.
        no_warps          = true,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
