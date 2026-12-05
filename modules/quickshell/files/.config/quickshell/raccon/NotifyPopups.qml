import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Popups in the top-right corner of the focused monitor.
PanelWindow {
  id: root

  screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
  visible: Notify.popups.length > 0
  anchors { top: true; right: true }
  margins { top: 10; right: 10 }
  implicitWidth: 348
  implicitHeight: Math.max(1, stack.implicitHeight + Theme.shadowOffset)
  color: "transparent"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-notifications"

  Column {
    id: stack
    spacing: 10
    Repeater {
      model: ScriptModel { values: Notify.popups }
      NotifyCard { required property var modelData; n: modelData; popup: true }
    }
  }
}
