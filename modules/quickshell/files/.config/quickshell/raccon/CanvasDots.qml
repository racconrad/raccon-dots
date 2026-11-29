import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Two dot grids that follow the canvas camera at different speeds, so panning and zooming read as depth.
// Self-contained: it only reads hypr-canvas's state file and draws above whatever wallpaper backend
// (awww, mpvpaper) is running, never touching it.
PanelWindow {
  id: root

  readonly property int cell: 64
  property real camX: 0
  property real camY: 0
  property real zoom: 1
  // Dot spacing doubles as the zoom halves, so the on-screen spacing stays between 48 and 96 px.
  readonly property real level: Math.ceil(Math.log(48 / (cell * root.zoom)) / Math.LN2)
  readonly property real gridScale: root.zoom * Math.pow(2, root.level)

  function apply(text) {
    let s;
    try { s = JSON.parse(text); } catch (_) { return; }
    camX = s.offset[0];
    camY = s.offset[1];
    zoom = s.zoom;
  }

  FileView {
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/hypr-canvas.state"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.apply(text())
  }

  // Short smoothing hides the jump between camera steps; Hyprland animates the windows meanwhile.
  Behavior on camX { enabled: Theme.animations; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
  Behavior on camY { enabled: Theme.animations; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
  Behavior on zoom { enabled: Theme.animations; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

  visible: Theme.canvasDots
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Bottom
  WlrLayershell.namespace: "raccon-canvas-dots"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region {}

  component Grid: Image {
    id: grid
    property real depth: 0.5
    property real radius: 1.5
    property real alpha: 0.3
    // Half a cell off, so the two grids never line up into one.
    property real phase: 0
    readonly property color dot: Theme.on_surface_variant
    // The tile is a vector image, so the dot colour follows the theme without repainting a canvas.
    source: "data:image/svg+xml;utf8," + encodeURIComponent(
      "<svg xmlns='http://www.w3.org/2000/svg' width='" + root.cell + "' height='" + root.cell + "'>"
      + "<circle cx='" + root.cell / 2 + "' cy='" + root.cell / 2 + "' r='" + radius + "' fill='rgb("
      + Math.round(dot.r * 255) + "," + Math.round(dot.g * 255) + "," + Math.round(dot.b * 255)
      + ")' fill-opacity='" + alpha + "'/></svg>")
    sourceSize: Qt.size(root.cell, root.cell)
    fillMode: Image.Tile
    smooth: true
    transformOrigin: Item.TopLeft
    scale: root.gridScale
    // Large enough to cover the window at the smallest scale (0.75) plus one cell of slack on each side.
    width: Math.ceil((root.width + 2 * 96) / 0.75 / root.cell) * root.cell
    height: Math.ceil((root.height + 2 * 96) / 0.75 / root.cell) * root.cell

    readonly property real step: root.cell * root.gridScale
    function wrap(shift) { return -(((shift % step) + step) % step) - step; }
    x: wrap(root.camX * depth * root.zoom + phase * step)
    y: wrap(root.camY * depth * root.zoom + phase * step)
  }

  Grid { depth: 0.3; radius: 1.2; alpha: 0.22; phase: 0.5 }
  Grid { depth: 0.65; radius: 2; alpha: 0.38 }
}
