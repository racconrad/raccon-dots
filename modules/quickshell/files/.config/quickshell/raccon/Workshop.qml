import QtQuick
import Quickshell
import Quickshell.Wayland

// Where the desktop gets rebuilt. The scrim stays light so changes show behind it.
PanelWindow {
  id: root
  signal closeRequested

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-float"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.55)
    MouseArea { anchors.fill: parent; onClicked: root.closeRequested() }
  }

  FocusScope {
    anchors.centerIn: parent
    width: Math.min(body.implicitWidth, root.width - 40)
    height: Math.min(body.implicitHeight, root.height - 40)
    focus: true
    Keys.onEscapePressed: root.closeRequested()

    MouseArea { anchors.fill: parent }
    WorkshopBody { id: body; anchors.fill: parent; focus: true; onCloseRequested: root.closeRequested() }
    PopIn { target: body }
  }
}
