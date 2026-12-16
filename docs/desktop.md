# Desktop

## Styles

The desktop uses the fixed **Collage** style: sharp Vocaloid/UTAU paper-cutout layers and bold ink slices. Surfaces, Rofi, Raccon Menu, window borders and Matugen app themes adapt together to the active wallpaper colors. Run `desktop-style apply` or change wallpapers to update colors.

## Raccon Menu and Quickshell overlays

Raccon Menu, the floating music/wallpaper/session cards, and the countdown chip run in a single resident Quickshell instance (`qs -c raccon`, defined in [`shell.qml`](../modules/quickshell/files/.config/quickshell/raccon/shell.qml)). Launchers (`desktop-menu`, `raccon-float`, `raccon-music`, `countdown`) drive `qs -c raccon ipc` through the Rust `raccon` binary.

Raccon Menu opens from the bar or with <kbd>Super</kbd>: app search, power modes, sound, Wi-Fi, Bluetooth, calendar, timer, and shortcuts.

## Pickers

Full-screen pickers open over IPC (`qs -c raccon ipc call raccon toggle NAME`) as mosaics of separate windows:

- `clipboard` (<kbd>Super</kbd>+<kbd>V</kbd>): `cliphist` history with search, All/Text/Images/Pinned filters and a Clear history button. Pinned entries live in `~/.local/state/raccon/clip-pins` (managed by `raccon-clip-pins`) and survive a wipe.
- `overview` (<kbd>Super</kbd>+<kbd>Tab</kbd>): workspaces with their windows; click a window to focus it.
- `emoji` (<kbd>Super</kbd>+<kbd>.</kbd>): emoji and symbols copied with `wl-copy`.
- `profiles` (<kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>P</kbd>): `raccon-profile save|load|list|delete NAME` stores wallpaper, palette, power mode and display mode.
- `session`, `display` and `wallpaper`: session actions, projection modes and the wallpaper wall.

## Notifications, indicators and utility screens

The shell is the notification server: popups close after the configured duration (1, 3, 5 or 8 s in Workshop → System) and stay in the center (<kbd>Super</kbd>+<kbd>N</kbd>), grouped by application, until dismissed. Volume, microphone and brightness keys go through `raccon-osd`.

| Shortcut | Screen or tool |
| --- | --- |
| <kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>I</kbd> | About Raccoon: version, machine, diagnostics |
| <kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>M</kbd> | System load, weather, colour picker and screen text |
| <kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>Y</kbd> | Lyrics of the playing track |
| <kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>A</kbd> | ASCII wallpaper that follows the audio (paused in Working and power-saving modes) |
| <kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>V</kbd> | Music stage, if a `music-foreground` Quickshell config is installed |

Weather is off until you save a city, which is sent to open-meteo.com. Opening the lyrics sends the track's artist, title, album and duration to lrclib.net.

## Bar position

The bar sits on the bottom edge by default. Cycle bottom, left, top and right from Workshop → Bar, or set `bar_position` in `~/.config/raccon/config.json`. Side bars drop labels that do not fit, such as network speeds and the date.

## Workshop

<kbd>Super</kbd>+<kbd>,</kbd> (or the menu's Config button) opens the workshop. Changes apply at once.

| Section | What it changes |
| --- | --- |
| Looks | Whole presets, plus one slot (`Mine`) for your own |
| Bar | Edge, distance, opacity, workspace count, open windows, clock, and the order or visibility of the status pieces |
| Windows | Hyprland gaps, border, corners, unfocused opacity, blur, shadows and animation speed |
| Style | Shell corner roundness, shadow depth, motion, wallpaper and palette |
| Colors | Where accents come from (wallpaper, Matugen style or your own colour), tuning, and fixed palettes you can retouch or refresh |
| Apps | Terminal, browser, file manager and launcher (`~/.config/raccon/apps.json`) |
| Daily | Focus length, battery and disk warnings, calculator and notes folder |
| More | Desktop toggles and weather |

Shell choices live in `~/.config/raccon/config.json`; without them nothing changes. Window choices are written to `~/.config/hypr/workshop.lua`, which loads before `power` mode rules and `custom.lua`, so both still win.

## Colour studio

Without choices in the Colors section the palette is built from the wallpaper as before. Needs the `desktop-styles` module. Choices live in `~/.config/raccon/palette.json`; the palettes are dark.

- **Wallpaper** builds the accents from the picture; pick which of its colours leads. **Matugen style** and **My colour** use the generator's accents, so the style choice shows.
- **Pin** keeps the previewed palette when the wallpaper changes. A pinned palette can be retouched, refreshed from the current wallpaper (**Update**) or unpinned.
- Colours too dim to read against the background are adjusted.

## Everyday helpers

Warnings and the calculator are off until switched on in the workshop's Daily section.

- **Focus mode** (<kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>D</kbd>): hides the bar, holds popups other than critical ones and starts the countdown, replacing one already running. Press again to end it. With SwayNC or Mako, popups are not held.
- **Warnings:** a notification at 20% and 10% battery, and when the system disk passes 90% and 95%.
- **Calculator:** type a sum or a conversion such as `10 km to mi` or `72 f to c` in the menu search; <kbd>Enter</kbd> copies the answer.
- **Quick note** (<kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>J</kbd>): <kbd>Ctrl</kbd>+<kbd>Enter</kbd> appends to `YYYY-MM-DD.md` in the folder you choose.

## Lock screen

The Quickshell lock shows the current wallpaper with a slow zoom; a video or gif wallpaper appears as a still frame.

`~/.local/bin/lock` uses gtklock until the Quickshell lock screen (<kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>L</kbd>) has unlocked successfully once; from then on it is the default and gtklock remains the fallback. Delete `lock_verified` from `~/.config/raccon/config.json` to go back.

## Power modes

With the `power` module, use the Raccon Menu power page to cycle Auto → Ahorro → Balanced → Complete → Working, or run `desktop-power set MODE`.

**Working** keeps widgets visible, turns off animations and animated wallpapers, and prevents idle suspend and auto-lock, so long-running agents keep going. Manual lock, manual suspend and lid close still work. `desktop-power set auto` goes back to automatic rules.

## Window management

Hyprland configuration is split into modular Lua files under `~/.config/hypr/` (one file per concern). Use `hypr-canvas` (`--setup hypr-canvas`) for the infinite canvas daemon.

## Zsh prompt

The Zsh module ships the **raccon** theme. It works with or without Oh My Zsh and needs no Nerd Font.

```text
╭─ raccon  ~/projects/raccon-dots  git:main +*?  3s
╰─ ❯
```

It shows git state (`+` staged, `*` modified, `?` untracked, `!` conflicts, `↑↓` ahead/behind), failed exit codes and slow command durations. Set `RACCON_PROMPT_ASCII=1` for plain ASCII, or `RACCON_PROMPT_GIT=0` to skip git in huge repos.

To use it in an existing Oh My Zsh setup, copy [`raccon.zsh-theme`](../modules/zsh/files/.oh-my-zsh/custom/themes/raccon.zsh-theme) into `${ZSH_CUSTOM:-$ZSH/custom}/themes/` and set `ZSH_THEME="raccon"`.

## Other hardware

- **Your overrides:** `~/.config/hypr/custom.lua` loads last and installs never replace an existing one. Put monitor scale, mirroring or keyboard rules there.
- **Keyboard:** the layout follows `/etc/vconsole.conf` or `/etc/default/keyboard`.
- **Desktop computers:** without a built-in panel, projection modes treat the first connector name (alphabetically) as the main screen.
- **Touch screens:** the bar shows keyboard and rotation buttons (<kbd>Super</kbd>+<kbd>Alt</kbd>+<kbd>K</kbd> and <kbd>O</kbd>); hold the rotation button to lock auto-rotation. The `touch` module installs `squeekboard` and `iio-sensor-proxy`.
- **Handheld consoles:** a portrait built-in panel is turned to landscape at login.
- **Lock screen without a keyboard:** only the Quickshell lock has an on-screen keypad (button at the bottom right). Unlock it once with `qs -c raccon ipc call raccon lock` so it replaces `gtklock`.
- **Monitor brightness:** without a backlight, `raccon-osd` uses DDC/CI through `ddcutil` on the first monitor found. Enable DDC/CI in the monitor menu and reboot once after installing `ddcutil`.

## Login, boot and authorization

- **SDDM theme:** `./extras/install-sddm.sh --preview`, then `--apply` (sudo, saves a backup). See [extras/sddm](../extras/sddm/README.md).
- **Boot splash:** Setup page, see [install](install.md#setup-actions).
- **Polkit dialogs:** `hyprpolkitagent` is included with the `hyprland` module.

## Bar shapes and pieces

Workshop → Bar offers the classic shape, a centred island or no bar. Pieces can be reordered, hidden, and some of their parts switched off. A hidden piece is not created, so it costs nothing. The workspaces, open windows and status sections can each be switched off.

Workspaces take one to ten entries with your own tags. The clock accepts a custom time and date format (Qt syntax: `HH`, `mm`, `ss`, `AP`, `ddd`, `MMM`). Workshop → Colors applies changes as you make them unless **Apply as you change** is off. The Workshop scales with the screen.

Workshop → System → Diagnostics runs `raccon doctor`, shows the shell's recent warnings, copies the report and restarts the shell.

## Your own widgets

Each `.json` file in `~/.config/raccon/widgets/` becomes a bar piece named after the file:

```json
{ "icon": "󰣇", "command": "checkupdates | wc -l", "interval": 600,
  "click": "kitty -e sudo pacman -Syu" }
```

| Field | Meaning |
| --- | --- |
| `command` | Required. Run with `sh -c`; the last line it prints is shown. Plain text or Waybar-style `{"text", "tooltip"}`. |
| `interval` | Seconds between runs. Leave it out to run once, or for a command that keeps printing. |
| `icon`, `label`, `tooltip` | Glyph beside the text, name in the piece list, hover text. |
| `click`, `rightClick`, `middleClick`, `scrollUp`, `scrollDown` | Commands run on that action. |

Widgets run nothing until **Run my widgets** is switched on in Workshop → Widgets. They can do anything your user can.
