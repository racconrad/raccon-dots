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
  readonly property bool island: Prefs.barStyle === "island"
  visible: !Focus.active

  // An island is anchored to one edge only, so the compositor centres it there.
  anchors {
    top: root.edge !== "bottom" && (!root.island || root.edge === "top")
    bottom: root.edge !== "top" && (!root.island || root.edge === "bottom")
    left: root.edge !== "right" && (!root.island || root.edge === "left")
    right: root.edge !== "left" && (!root.island || root.edge === "right")
  }
  // The compositor ignores margins on edges the bar is not anchored to.
  margins { top: Prefs.barGap; bottom: Prefs.barGap; left: Prefs.barGap; right: Prefs.barGap }
  implicitWidth: island && !Theme.barVertical && content.item ? content.item.implicitWidth : 64
  implicitHeight: island && Theme.barVertical && content.item ? content.item.implicitHeight : 64
  color: "transparent"
  exclusionMode: ExclusionMode.Normal
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "raccon-bar"
  WlrLayershell.exclusiveZone: 64

  FontLoader {
    id: evaFont
    source: "fonts/Eva-Icons.ttf"
  }
  readonly property string iconFont: evaFont.name || "Eva-Icons"

  Loader {
    id: content
    anchors.fill: parent
    sourceComponent: root.island ? islandBar : classicBar
    opacity: root.hidden ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.motionBase } }
  }

  Component {
    id: classicBar
    BarContent { iconFont: root.iconFont; musicOpen: root.musicOpen }
  }
  Component {
    id: islandBar
    IslandContent {
      iconFont: root.iconFont; musicOpen: root.musicOpen
      run: root.screen ? (Theme.barVertical ? root.screen.height : root.screen.width) : 1920
    }
  }
}
