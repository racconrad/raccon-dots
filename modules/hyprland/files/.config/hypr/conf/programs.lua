-- Commands shared by the bind and autostart modules.
return {
    terminal = "kitty",
    files    = "~/.local/bin/explore",
    browser  = "brave",
    launcher = "~/.local/bin/desktop-menu",
    search   = "qs -c raccon ipc call raccon openMenu 1",
    lock     = "~/.local/bin/lock",
    session  = "~/.local/bin/raccon-float session",
    shot     = "~/.local/bin/raccon-capture",
}
