import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
  id: root
  signal closeRequested
  property bool musicOpen: false
  // Fades the bar out while a full-screen picker shows the bare wallpaper.
  property bool hidden: false
  readonly property string edge: Theme.barPosition
  visible: !Focus.active

  anchors {
    top: root.edge !== "bottom"
    bottom: root.edge !== "top"
    left: root.edge !== "right"
    right: root.edge !== "left"
  }
  // The compositor ignores margins on edges the bar is not anchored to.
  margins { top: Prefs.barGap; bottom: Prefs.barGap; left: Prefs.barGap; right: Prefs.barGap }
  implicitWidth: 64
  implicitHeight: 64
  color: "transparent"
  exclusionMode: ExclusionMode.Normal
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "raccon-bar"
  WlrLayershell.exclusiveZone: 64

  FontLoader {
    id: evaFont
    source: "fonts/Eva-Icons.ttf"
  }

  BarContent {
    anchors.fill: parent
    iconFont: evaFont.name || "Eva-Icons"
    musicOpen: root.musicOpen
    opacity: root.hidden ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.motionBase } }
  }
}
