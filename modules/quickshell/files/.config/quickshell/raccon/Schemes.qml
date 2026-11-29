import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Palette style picker: the matugen scheme styles as a mosaic of windows (replaces the fuzzel menu).
PanelWindow {
  id: root
  signal closeRequested

  property string current: ""
  property bool closing: false
  readonly property var schemes: [
    { id: "scheme-tonal-spot", name: "Tonal spot", note: "Material default" },
    { id: "scheme-vibrant", name: "Vibrant", note: "Saturated" },
    { id: "scheme-expressive", name: "Expressive", note: "Bold, shifted hues" },
    { id: "scheme-rainbow", name: "Rainbow", note: "Colorful accents" },
    { id: "scheme-fruit-salad", name: "Fruit salad", note: "Playful hues" },
    { id: "scheme-content", name: "Content", note: "Faithful to the wallpaper" },
    { id: "scheme-fidelity", name: "Fidelity", note: "Faithful, richer accents" },
    { id: "scheme-neutral", name: "Neutral", note: "Soft greys" },
    { id: "scheme-monochrome", name: "Monochrome", note: "Black and white" }
  ]
  readonly property var sizes: [[220, 130], [170, 100], [190, 150], [160, 110], [230, 100], [180, 130], [200, 120], [170, 150], [210, 110]]
  readonly property var shapes: [[44, 12, 12, 12], [12, 36, 12, 36], [12, 12, 44, 12], [36, 12, 36, 12]]
  readonly property var tones: ["primary", "secondary", "tertiary"]

  function dismiss() { if (!closing) { closing = true; closeTimer.start(); } }
  function pick(id) {
    Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/wallpaper-scheme", id]);
    dismiss();
  }

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-schemes"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Timer { id: closeTimer; interval: 320; onTriggered: root.closeRequested() }
  Shortcut { sequence: "Escape"; onActivated: root.dismiss() }

  Process {
    running: true
    command: ["cat", Quickshell.env("HOME") + "/.config/matugen/scheme"]
    stdout: StdioCollector { onStreamFinished: root.current = text.trim() }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 360; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Flow {
    anchors.centerIn: parent
    width: Math.min(parent.width * 0.7, 760)
    spacing: 24
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 260 } }

    Repeater {
      model: root.schemes
      MosaicTile {
        id: tile
        required property var modelData
        required property int index
        width: root.sizes[index][0]; height: root.sizes[index][1]
        radii: root.shapes[index % 4]; tilt: [-1.5, 1.2, -0.8, 1.6][index % 4]
        icon: ""
        title: modelData.name + (modelData.id === root.current ? " - now" : "")
        tone: root.tones[index % 3]
        PopIn { target: tile; mode: "fly"; delay: index * 45; from: 0.9; dy: 40; spin: index % 2 ? 3 : -3 }
        onTriggered: root.pick(modelData.id)
      }
    }
  }

  Sticker { x: parent.width * 0.15; y: 40; text: "PALETTE STYLE"; tone: "paper"; tilt: -3 }
}
