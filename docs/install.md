# Installing Raccon Dots

## Requirements

- Linux, **Python 3.11+**, a UTF-8 terminal and a writable user HOME.
- **Wayland and Hyprland** for the desktop modules.
- **Arch / CachyOS, pacman and sudo** for automatic dependency installation. On other distributions, install the apps yourself and apply configuration only.
- Internet access when downloading packages, plugins or extensions.

The installer does not change the display manager, enable system services or change the login shell. Configure login, network, Bluetooth, PipeWire and power-profiles-daemon on the system as needed.

## Starting profiles

| Profile | Contents |
| --- | --- |
| `profiles/hyprland-desktop.json` | Full Hyprland desktop with Quickshell overlays, `hypr-canvas` setup and wallpaper colors |
| `profiles/raccoon-desktop.json` | Full Hyprland desktop, tools, wallpaper colors and AI skills |
| `profiles/light-desktop.json` | The desktop with compact widgets, quiet theme and no transitions |
| `profiles/terminal-only.json` | Terminal, shell and CLI tools |
| `profiles/default.json` | Base desktop; no package installation |

Press **`r`** in the installer to load a profile, then review it before installing.

## Installer pages

**Arrows** move, **Space/Enter** select, **Tab/Shift+Tab** switch pages. `--plain` uses numbered input (`1 3 5`). `[x]` is selected; `[+]` is required by another selection.

| Key | Page / action |
| --- | --- |
| `f` | Features: Hyprland, dock, panels, Quickshell, power, themes, wallpapers, audio, styles |
| `a` | Apps: terminal, shell, launcher, notifications, locker, browser, editors, tools, AI |
| `l` | Alternative app for each role |
| `p` | Package dependencies and optional extras |
| `s` | Setup: editor plugins/extensions, boot splash, hypr-canvas build |
| `?` | Explain the focused component and its dependencies |
| `c` | Refresh checks |
| `v` | Review planned files and setup |
| `w` | Export the selection to `profiles/personal.json` |
| `h` | Restore a previous installation |
| `i` | Check, review and install |

Nothing is installed while browsing or checking.

### Alternatives

| Role | Options |
| --- | --- |
| Terminal | Kitty, Alacritty |
| Shell | Zsh, Fish |
| Launcher | Raccon Menu, Fuzzel, Rofi |
| Notifications | Raccon shell, SwayNC, Mako |
| Screen lock | GTKLock, Swaylock |
| Browser | Firefox, Chromium |
| File manager | Dolphin, Thunar |

Packages are installed with `sudo pacman -S --needed`, keeping pacman's confirmation. Installed packages (including AUR builds) are kept.

## Command line

```sh
# Show every change without writing or downloading
./install.sh --dry-run --files

# Check a setup; nonzero exit status on blockers
./install.sh --profile profiles/raccoon-desktop.json --check

# Install a setup with its packages
./install.sh --profile profiles/raccoon-desktop.json --yes

# Save a selection as a profile
./install.sh --modules terminal,shell,tools --shell fish \
  --save-profile profiles/my-laptop.json --yes
```

Each run starts from the last installed choices in `~/.rdot`; `--profile` takes precedence. `--modules` without a profile adds to the previous selection.

## Your applications

Shortcuts, the bar and the menu open the terminal, browser, file manager, launcher and notification center you chose. A browser or file manager you did not select stays the system default.

To use any other program, create `~/.config/raccon/apps.json`; installs and updates never write it:

```json
{ "terminal": "foot", "browser": "librewolf", "filemanager": "nautilus" }
```

`terminal` must accept `-e command`. `launcher` accepts `desktop-menu`, `fuzzel`, `rofi` or a command; `notifications` accepts `raccon-notifications`, `swaync` or `mako` and applies after restarting the shell.

## Setup actions

Raccon Menu runs on the `raccon` binary, so installing it always builds `crates/raccon` into `~/.local/bin` (needs Rust; `rustup` works). `--update` copies configuration only; run the installer again to rebuild.

The Setup page can install the VS Code extensions in [`extras/vscode-extensions.txt`](../extras/vscode-extensions.txt), sync Neovim plugins, or install the **Raccon Code** boot splash ([`extras/plymouth/raccon-code`](../extras/plymouth/raccon-code)). The splash needs sudo and the `plymouth` initramfs hook already enabled.

## Recovery

Replaced files are backed up under `~/.local/state/raccon-dots/backups/TIMESTAMP-ID/`. Restore with **`h`** or:

```sh
./install.sh --restore ~/.local/state/raccon-dots/backups/TIMESTAMP-ID --yes
```

`./install.sh --update` refuses to replace files you edited after installing and lists them; `--force-update` replaces them.

Reinstalling, or updating every installed module, also removes files that a newer version no longer ships, unless you edited them; they are backed up too.

Restore newest first. Files edited after installing stop the restore instead of being overwritten. Restoring does not uninstall packages, or editor plugins.
