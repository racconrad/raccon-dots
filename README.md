# Raccon Dots

```text
⠀⠀⠀⠀⢀⣠⠤⠒⠒⠒⠒⠒⠒⠤⠤⣀⣀⣀⣀⣀⡤⠤⠤⠄⠤⡤⣲⣽⡇⠀
⠀⠀⡠⠖⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠁⠉⠁⠀⠀⠚⠛⠿⠰⠟⣿⡇⠀
⠀⡴⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡏⠀⠀⠀⠀⠙⡄⠀
⢰⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣇⠀⢸⣿⣷⣦⡇⠀
⣼⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⡿⠷⣄⠉⠛⠈⠀⠀
⣇⠀⠀⠀⠀⣧⠀⠀⠀⠀⠀⠈⢦⠀⠀⠀⠀⠀⠀⠀⠀⣼⣆⠀⠈⢂⠀⣀⣡⠀
⠹⣴⣿⣶⣶⣿⣆⠀⠀⠀⠀⠀⠈⣷⡀⠀⠀⠀⠀⠀⠰⠿⠿⠦⠤⠶⣷⣿⣧⣄
⠀⢻⣩⣶⣿⣾⣏⠢⠀⠀⠀⠀⠀⢻⠈⠑⢄⠀⠀⢀⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠈⠿⢋⣥⣶⣿⣆⠑⡀⠀⠀⠀⡞⠀⠀⠈⢶⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠈⢼⡿⠋⢀⣠⣵⡘⢦⣤⣬⣤⣴⣤⣄⠘⠿⠶⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠁⢴⣿⡟⠉⢑⡌⠉⠉⠉⠛⠳⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠙⢄⣾⡿⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
```

Your personal desktop, packed for the next machine. Version **1.1.0**, defined in [`.rdot`](.rdot).

## Gallery

![Raccon desktop with the Night style: clock, pixel widgets, workspaces, taskbar and status bar](assets/screenshots/desktop.jpg)

Raccon Menu and floating cards run in Quickshell (`qs -c raccon`), driven over IPC by the Rust `raccon` binary. Raccon Menu opens from the bar or with <kbd>Super</kbd>: search apps, switch power modes, control audio, Wi-Fi and Bluetooth, and look up every shortcut.

| Shortcuts | Power modes |
| :---: | :---: |
| ![Raccon Menu with the shortcuts panel](assets/screenshots/menu-shortcuts.jpg) | ![Raccon Menu with the power modes panel](assets/screenshots/menu-modes.jpg) |

The desktop uses the **Collage** style: sharp Vocaloid/UTAU-inspired paper-cutout layers and bold ink slices. The Quickshell bar and widgets, Raccon Menu, window borders and app themes follow your wallpaper's Material You colors automatically.

<table>
<tr>
<td width="60%"><img src="modules/desktop-styles/files/.local/share/raccon/sddm/raccon/preview.png" alt="Raccon SDDM login screen"></td>
<td width="40%"><img src="extras/plymouth/raccon-code/raccoon.png" alt="Raccoon Plymouth boot splash"></td>
</tr>
<tr>
<td align="center">Login screen for SDDM (<code>extras/install-sddm.sh</code>)</td>
<td align="center">Boot splash that types code (<code>--setup plymouth</code>)</td>
</tr>
</table>

## Install

Needs Linux, Python 3.11+, Hyprland and, for Raccon Menu, Rust. Automatic package installation needs Arch or CachyOS.

```sh
git clone https://github.com/racconrad/raccon-dots.git ~/projects/raccon-dots
cd ~/projects/raccon-dots
./install.sh                                          # interactive installer
./install.sh --profile profiles/hyprland-desktop.json # full desktop
```

The installer previews every change, backs up the files it replaces and lets you restore them with `h`.

## Use

| Keys | Does |
| --- | --- |
| Super+Space | Launcher: apps, open windows, system actions, sums and unit conversions; `>` runs a command, `/` or `~` opens a path, the last row searches the web |
| Super+Shift+S | Capture panel: screenshots, screen recording, recording audio source |
| Super+Print / Super+Ctrl+Print | Start or stop a recording / pause or resume it |
| Super+Ctrl+Alt+A | Line the focused window up with its neighbours |
| Super+Ctrl+Alt+R, C, G | Tidy the windows on screen as a row, a column or a grid |

A full-screen recording draws nothing on screen, so nothing ends up in the video; an area recording shows its frame and controls outside the area. Finished recordings convert to GIF or MP3 from the preview card. The full list of keys is in `~/.config/hypr/shortcuts.md`.

## Configure

Open the workshop (Settings in the launcher). Each page writes `~/.config/raccon/config.json`:

- **Music**: indicator style (bars, mirror, dots, beams, pulse), colour, bands, width.
- **Tools**: launcher results, web search engine, recording audio.
- **Canvas**: marks behind the windows (dots, crosses, lines; solid, dashed, dotted), spacing, weight, strength, and the minimap.
- **Plugins**: switch plugins on and tune their settings.

Alignment distance, gap and grid size live in `~/.config/hypr-canvas/config` (`snap`, `gap`, `grid`).

### Plugins

A plugin is a folder in `~/.config/raccon/plugins/<name>/` with a `plugin.json`:

```json
{
  "name": "Hello",
  "launcher": [{ "title": "Say hello", "words": "hello greet", "command": ["notify-send", "Hello"] }],
  "visualizers": ["Ribbon"],
  "main": "Main.qml",
  "settings": [{ "key": "loud", "label": "Loud greeting", "type": "switch", "default": false }]
}
```

`visualizers/Ribbon.qml` becomes a music style. `Main.qml` runs inside the shell and receives `api` (`setting`, `run`, `notify`) once `onApiChanged` fires. Plugins run with your user's permissions, so each one is off until you switch it on.

## Docs

- [Install](docs/install.md): requirements, profiles, installer keys, CLI, recovery
- [Desktop](docs/desktop.md): styles, Raccon Menu, power modes, tiling, Kitty panel, Zsh prompt
- [Maintenance](docs/maintenance.md): `rdot`, AI skills, what is never shipped, tests

## License

[MIT](LICENSE). Bundled third-party fonts, icons and the Neovim starter keep their own licenses.
