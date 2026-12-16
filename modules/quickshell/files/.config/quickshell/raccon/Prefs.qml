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
