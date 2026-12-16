import QtQuick
import Quickshell

Column {
  id: root
  spacing: 6
  // Emitted when another window takes over.
  signal leaving

  readonly property var sceneNames: ({ "": "Image or video", aurora: "Aurora", stars: "Stars", rain: "Rain", ascii: "ASCII" })

  function run(args) { Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call"].concat(args)); }

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }

  ConfigWorkspaceProfile { width: root.width }

  ConfigRow {
    width: root.width; label: "Background"; icon: root.glyph(0xf0e09); on: Theme.liveScene !== ""
    state_: "Now: " + (root.sceneNames[Theme.liveScene] ?? Theme.liveScene) + ". Opens the wallpaper picker"
    onTriggered: { root.run(["raccon", "open", "wallpaper"]); root.leaving(); }
    ConfigPill { text: "Change"; active: false; rest: Theme.secondary_container; enabled: false }
  }
  ConfigRow {
    width: root.width; label: "Canvas on this workspace"; icon: root.glyph(0xf06e4); on: CanvasState.on
    state_: CanvasState.on ? "On: windows float freely and can be panned" : "Off: windows tile"
    onTriggered: CanvasState.toggle()
    ConfigSwitch { on: CanvasState.on }
  }
  ConfigRow {
    width: root.width; label: "Canvas dots"; icon: root.glyph(0xf01d8); on: Theme.canvasDots
    state_: "A dot grid that moves with the canvas camera"
    onTriggered: Theme.setting("canvas_dots", !Theme.canvasDots)
    ConfigSwitch { on: Theme.canvasDots }
  }
}
