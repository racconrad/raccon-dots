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
    width: body.implicitWidth
    height: body.implicitHeight
    // A share of the screen, so it reads the same on a laptop and on a 4K monitor.
    scale: Math.min(2, root.width * 0.82 / width, root.height * 0.88 / height)
    focus: true
    Keys.onEscapePressed: root.closeRequested()

    MouseArea { anchors.fill: parent }
    WorkshopBody { id: body; anchors.fill: parent; focus: true; onCloseRequested: root.closeRequested() }
    PopIn { target: body }
  }
}
