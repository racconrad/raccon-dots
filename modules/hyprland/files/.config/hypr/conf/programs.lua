-- Commands shared by the bind and autostart modules.
return {
    -- raccon-open resolves these per user; ~/.config/raccon/apps.json changes them.
    terminal = "~/.local/bin/raccon-open terminal",
    files    = "~/.local/bin/raccon-open filemanager",
    browser  = "~/.local/bin/raccon-open browser",
    launcher = "~/.local/bin/raccon-open launcher",
    notifications = "~/.local/bin/raccon-open notifications",
    search   = "qs -c raccon ipc call raccon openMenu 1",
    lock     = "~/.local/bin/lock",
    session  = "~/.local/bin/raccon-float session",
    shot     = "~/.local/bin/raccon-capture",
}
