import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

// Minimap of the hypr-canvas camera: every window, the visible area outlined, the focused window filled.
// hypr-canvas rewrites its state file on every camera change; the map shows while it changes and fades
// out after a pause. Click it to move the camera there. Nothing runs while the camera is still.
PanelWindow {
  id: root

  readonly property int mapW: Prefs.canvasMapCompact ? 136 : 184
  readonly property int mapH: Prefs.canvasMapCompact ? 72 : 96
  readonly property int pad: 10

  property var windows: []
  property var viewport: ({ x: 0, y: 0, w: 1, h: 1 })
  property real zoom: 1
  property var offset: [0, 0]
  property bool shown: false
  // "always" keeps the map up, "off" never shows it; otherwise it appears while the camera moves.
  readonly property bool up: Prefs.canvasMap !== "off" && (Prefs.canvasMap === "always" || shown)
  // The home view (camera at the origin) and the windows frame the map, so panning mostly moves only the outline.
  readonly property var home: ({ x: 0, y: 0, w: viewport.w * zoom, h: viewport.h * zoom })
  readonly property string active: Hyprland.activeToplevel ? "0x" + Hyprland.activeToplevel.address : ""

  readonly property var bounds: {
    // A fixed frame only holds the windows and the home view, so panning moves the outline and nothing
    // else; a following frame always fits the outline and reframes when the camera leaves everything behind.
    const fixed = Prefs.canvasMapFixed;
    let x1 = fixed ? home.x : Math.min(home.x, viewport.x), y1 = fixed ? home.y : Math.min(home.y, viewport.y);
    let x2 = fixed ? home.x + home.w : Math.max(home.x + home.w, viewport.x + viewport.w);
    let y2 = fixed ? home.y + home.h : Math.max(home.y + home.h, viewport.y + viewport.h);
    for (const w of windows) {
      x1 = Math.min(x1, w.x); y1 = Math.min(y1, w.y);
      x2 = Math.max(x2, w.x + w.w); y2 = Math.max(y2, w.y + w.h);
    }
    return { x: x1, y: y1, w: Math.max(1, x2 - x1), h: Math.max(1, y2 - y1) };
  }
  readonly property real scaleK: Math.min((mapW - 2 * pad) / bounds.w, (mapH - 2 * pad) / bounds.h)
  readonly property real originX: (mapW - bounds.w * scaleK) / 2 - bounds.x * scaleK
  readonly property real originY: (mapH - bounds.h * scaleK) / 2 - bounds.y * scaleK

  function apply(text) {
    let s;
    try { s = JSON.parse(text); } catch (_) { return; }
    windows = s.windows;
    viewport = s.viewport;
    zoom = s.zoom;
    offset = s.offset;
    shown = true;
    if (Prefs.canvasMap === "fade") hideTimer.restart();
  }

  FileView {
    path: Quickshell.env("XDG_RUNTIME_DIR") + "/hypr-canvas.state"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.apply(text())
  }

  // Stays up while the pointer is over it, so there is time to click.
  Timer { id: hideTimer; interval: 1600; onTriggered: if (hover.hovered) restart(); else root.shown = false }

  visible: up || card.opacity > 0
  anchors { bottom: true; right: true }
  margins { bottom: Theme.barPosition === "bottom" ? 74 : 14; right: Theme.barPosition === "right" ? 80 : 14 }
  implicitWidth: mapW + 12
  implicitHeight: mapH + 12
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-canvas-map"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: card }

  Item {
    id: card
    width: root.mapW
    height: root.mapH
    opacity: root.up ? 1 : 0
    scale: root.up ? 1 : 0.94
    transformOrigin: Item.BottomRight
    HoverHandler { id: hover }

    // Moves the camera so the clicked canvas point sits in the middle of the view.
    TapHandler {
      cursorShape: Qt.PointingHandCursor
      onTapped: point => {
        const cx = (point.position.x - root.originX) / root.scaleK;
        const cy = (point.position.y - root.originY) / root.scaleK;
        const x = Math.round(root.offset[0] + cx - (root.viewport.x + root.viewport.w / 2));
        const y = Math.round(root.offset[1] + cy - (root.viewport.y + root.viewport.h / 2));
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-canvas", "camera", String(x), String(y)]);
      }
    }

    Behavior on opacity { NumberAnimation { duration: Theme.motionBase } }
    Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }

    Paper {
      anchors.fill: parent
      radius: 14
      shadowOffset: 5
    }

    Item {
      anchors.fill: parent
      clip: true

      Repeater {
        model: root.windows
        Rectangle {
          required property var modelData
          x: root.originX + modelData.x * root.scaleK
          y: root.originY + modelData.y * root.scaleK
          width: Math.max(2, modelData.w * root.scaleK)
          height: Math.max(2, modelData.h * root.scaleK)
          radius: 2
          color: modelData.addr === root.active ? Theme.primary : Theme.surface_container_highest
          border.width: 1
          border.color: Theme.outline
        }
      }

      Rectangle {
        x: root.originX + root.viewport.x * root.scaleK
        y: root.originY + root.viewport.y * root.scaleK
        width: root.viewport.w * root.scaleK
        height: root.viewport.h * root.scaleK
        color: Qt.rgba(Theme.tertiary.r, Theme.tertiary.g, Theme.tertiary.b, 0.14)
        border.width: 2
        border.color: Theme.tertiary
        radius: 3
        Behavior on x { enabled: Theme.animations; NumberAnimation { duration: 90 } }
        Behavior on y { enabled: Theme.animations; NumberAnimation { duration: 90 } }
      }
    }

    Text {
      anchors { left: parent.left; bottom: parent.bottom; margins: 6 }
      text: Math.round(root.zoom * 100) + "%"
      font.family: Theme.fontMono
      font.pixelSize: Prefs.canvasMapCompact ? 9 : 11
      color: Theme.on_surface_variant
    }
  }
}
