import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// On-screen level and mode indicator, fed over IPC.
PanelWindow {
  id: root

  property string kind: "volume"
  property int percent: 0
  property bool muted: false
  // Set while a mode is announced instead of a level.
  property var mode: null
  readonly property var modes: ({
    "canvas": { glyph: 0xf06e4, label: "Canvas", on: true, accent: Theme.primary },
    "tiling": { glyph: 0xf056e, label: "Tiling", on: true, accent: Theme.tertiary },
    "night-on": { glyph: 0xf0594, label: "Night", on: true, accent: Theme.tertiary },
    "night-off": { glyph: 0xf0594, label: "Day", on: false, accent: Theme.tertiary },
    "dnd-on": { glyph: 0xf009b, label: "Silent", on: true, accent: Theme.secondary },
    "dnd-off": { glyph: 0xf009a, label: "Alerts", on: false, accent: Theme.secondary }
  })
  readonly property string glyph: kind === "brightness" ? "󰃠"
    : kind === "mic" ? (muted ? "󰍭" : "󰍬") : (muted ? "󰖁" : "󰕾")

  property bool shown: false

  function show(nextKind, nextPercent, nextMuted) {
    root.mode = null;
    root.kind = nextKind;
    root.percent = nextPercent;
    root.muted = nextMuted;
    reveal();
  }

  function showMode(name) {
    if (!root.modes[name]) return;
    root.mode = root.modes[name];
    reveal();
    dial.pop();
  }

  function reveal() {
    const target = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
    if (root.screen !== target) root.screen = target;
    if (!root.shown) dial.pop();
    root.shown = true;
    hideTimer.restart();
  }

  visible: shown
  anchors { bottom: true }
  margins { bottom: 96 }
  implicitWidth: 210
  implicitHeight: 210
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-osd"

  // restart() would flip a running-bound visibility off and on; a separate flag keeps the window up between key repeats.
  Timer { id: hideTimer; interval: 1400; onTriggered: root.shown = false }

  OsdDial {
    id: dial
    anchors.centerIn: parent
    glyph: root.mode ? String.fromCodePoint(root.mode.glyph) : root.glyph
    label: root.mode?.label ?? ""
    percent: root.mode ? (root.mode.on ? 100 : 0) : root.percent
    muted: !root.mode && root.muted
    accent: root.mode ? root.mode.accent : root.kind === "brightness" ? Theme.tertiary : root.kind === "mic" ? Theme.secondary : Theme.primary
  }
}
