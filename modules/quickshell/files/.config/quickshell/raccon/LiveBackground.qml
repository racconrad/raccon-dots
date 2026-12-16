import QtQuick
import Quickshell
import Quickshell.Wayland

// The chosen live scene drawn over the wallpaper and under every window. ASCII is a separate overlay.
Scope {
  id: root

  readonly property bool wanted: Theme.liveScene !== "" && Theme.liveScene !== "ascii"

  Variants {
    model: root.wanted ? Quickshell.screens : []
    PanelWindow {
      required property var modelData
      screen: modelData
      anchors { top: true; bottom: true; left: true; right: true }
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.namespace: "raccon-live"
      SceneHost { anchors.fill: parent; kind: Theme.liveScene; running: Prefs.ambient }
    }
  }
}
