pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Look preferences set in the workshop. A hand-edited file can hold anything, so values are clamped.
Singleton {
  id: root

  // Working and power-saving modes promise no continuous effects.
  property string powerMode: "complete"
  readonly property bool ambient: powerMode !== "working" && powerMode !== "performance"

  FileView {
    path: Quickshell.env("HOME") + "/.local/state/desktop-power/status.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { root.powerMode = JSON.parse(text()).mode ?? "complete"; } catch (e) {} }
  }

  function number(key, fallback, low, high) {
    const value = Theme.settings[key];
    return typeof value === "number" && isFinite(value) ? Math.max(low, Math.min(high, value)) : fallback;
  }

  readonly property real roundness: number("ui_radius", 100, 0, 150) / 100
  readonly property int shadow: number("ui_shadow", 5, 0, 10)
  readonly property real pace: ({ calm: 1.6, snappy: 0.6 })[Theme.settings.ui_motion] ?? 1
  readonly property int barGap: number("bar_gap", 10, 0, 24)
  readonly property real barOpacity: number("bar_opacity", 100, 30, 100) / 100
  readonly property int barWorkspaces: number("bar_workspaces", 0, 0, 10)
  readonly property bool barApps: Theme.settings.bar_apps !== false
  readonly property string barStyle: ["island", "off"].includes(Theme.settings.bar_style) ? Theme.settings.bar_style : "classic"
  // Own labels for workspaces 1, 2, 3...; missing ones keep their number.
  readonly property var workspaceTags: String(Theme.settings.workspace_tags ?? "").split(/\s+/).filter(tag => tag).map(tag => tag.slice(0, 8))
  readonly property string clockFormat: String(Theme.settings.clock_format ?? "")
  readonly property string dateFormat: String(Theme.settings.date_format || "ddd d MMM")
  // Music indicator: a built-in style or the name of a file in ~/.config/raccon/visualizers.
  readonly property string vizStyle: typeof Theme.settings.viz_style === "string" && /^([\w.-]+|plugin\/[\w.-]+\/[\w.-]+)$/.test(Theme.settings.viz_style) ? Theme.settings.viz_style : "bars"
  readonly property string vizTone: ["primary", "secondary", "tertiary", "text"].includes(Theme.settings.viz_tone) ? Theme.settings.viz_tone : "mixed"
  readonly property int vizBands: number("viz_bands", 12, 4, 12)
  readonly property int vizWidth: number("viz_width", 4, 2, 8)
  // Canvas backdrop: the marks that follow the camera, and the minimap.
  readonly property string canvasStyle: ["lines", "crosses"].includes(Theme.settings.canvas_style) ? Theme.settings.canvas_style : "dots"
  readonly property string canvasDash: ["dashed", "dotted"].includes(Theme.settings.canvas_dash) ? Theme.settings.canvas_dash : "solid"
  readonly property int canvasCell: number("canvas_cell", 64, 32, 160)
  readonly property int canvasWeight: number("canvas_weight", 2, 1, 4)
  readonly property real canvasOpacity: number("canvas_opacity", 100, 20, 100) / 100
  readonly property string canvasMap: ["always", "off"].includes(Theme.settings.canvas_map) ? Theme.settings.canvas_map : "fade"
  readonly property bool canvasMapCompact: Theme.settings.canvas_map_size !== "normal"
  readonly property bool canvasMapFixed: Theme.settings.canvas_map_frame !== "follow"
  // Launcher: a search engine name or an https address with %s, and what the list may include.
  readonly property string launcherEngine: typeof Theme.settings.launcher_engine === "string" && (["duckduckgo", "google", "brave", "startpage"].includes(Theme.settings.launcher_engine)
    || /^https:\/\/[^\s]*%s[^\s]*$/.test(Theme.settings.launcher_engine)) ? Theme.settings.launcher_engine : "duckduckgo"
  readonly property int launcherRows: number("launcher_rows", 7, 3, 10)
  readonly property bool launcherWeb: Theme.settings.launcher_web !== false
  readonly property bool launcherWindows: Theme.settings.launcher_windows !== false
  readonly property bool launcherUsage: Theme.settings.launcher_usage !== false
  readonly property bool lockPower: Theme.settings.lock_power !== false
  // Parts of a bar piece are shown unless switched off.
  function option(key) { return Theme.settings[key] !== false; }
  readonly property bool clock12h: Theme.settings.clock_12h === true
  readonly property bool clockDate: Theme.settings.clock_date !== false
  readonly property bool clockSeconds: Theme.settings.clock_seconds === true
  readonly property bool lockKeypad: Theme.settings.lock_keypad !== false
  readonly property bool lockMotion: Theme.settings.lock_motion !== false
  readonly property bool lockClock: Theme.settings.lock_clock === true
  readonly property int focusMinutes: number("focus_minutes", 25, 1, 180)
  readonly property bool alertBattery: Theme.settings.alert_battery === true
  readonly property bool alertDisk: Theme.settings.alert_disk === true
  readonly property bool calculator: Theme.settings.calculator === true
  readonly property string notesDir: typeof Theme.settings.notes_dir === "string" ? Theme.settings.notes_dir : ""
}
