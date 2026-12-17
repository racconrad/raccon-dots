import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Two grids (dots, crosses or lines) that follow the canvas camera at different speeds, so panning and zooming read as depth.
// Self-contained: it only reads hypr-canvas's state file and draws above whatever wallpaper backend
// (awww, mpvpaper) is running, never touching it.
PanelWindow {
  id: root

  readonly property int cell: Prefs.canvasCell
  property real camX: 0
  property real camY: 0
  property real zoom: 1
  // Spacing doubles as the zoom halves, so the on-screen spacing stays between 75% and 150% of the cell.
  readonly property real level: Math.ceil(Math.log(cell * 0.75 / (cell * root.zoom)) / Math.LN2)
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
    // The tile is a vector image, so the colour follows the theme without repainting a canvas.
    readonly property string rgb: "rgb(" + Math.round(dot.r * 255) + "," + Math.round(dot.g * 255) + "," + Math.round(dot.b * 255) + ")"
    readonly property string dash: ({ dashed: "10 8", dotted: "1 7" })[Prefs.canvasDash] ?? ""
    readonly property string mark: {
      const c = root.cell / 2, w = radius * 2 * Prefs.canvasWeight / 2, arm = root.cell / 8;
      if (Prefs.canvasStyle === "lines")
        return "<path d='M0 " + c + "H" + root.cell + "M" + c + " 0V" + root.cell + "' stroke='" + rgb + "' stroke-width='" + w / 2
          + "' stroke-dasharray='" + dash + "' stroke-linecap='" + (Prefs.canvasDash === "dotted" ? "round" : "butt") + "'/>";
      if (Prefs.canvasStyle === "crosses")
        return "<path d='M" + (c - arm) + " " + c + "H" + (c + arm) + "M" + c + " " + (c - arm) + "V" + (c + arm) + "' stroke='" + rgb
          + "' stroke-width='" + w / 2 + "' stroke-linecap='round'/>";
      return "<circle cx='" + c + "' cy='" + c + "' r='" + radius * Prefs.canvasWeight / 2 + "' fill='" + rgb + "'/>";
    }
    source: "data:image/svg+xml;utf8," + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' width='" + root.cell
      + "' height='" + root.cell + "' opacity='" + alpha * Prefs.canvasOpacity + "'>" + mark + "</svg>")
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
