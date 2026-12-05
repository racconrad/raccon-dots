import QtQuick
import Quickshell
import Quickshell.Wayland

// Centered card over a scrim; Escape or a click outside closes it.
PanelWindow {
  id: root

  signal closeRequested
  property string title: ""
  property int cardWidth: 460
  default property alias content: body.data

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-float"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    MouseArea { anchors.fill: parent; onClicked: root.closeRequested() }
  }

  FocusScope {
    anchors.centerIn: parent
    width: root.cardWidth
    height: Math.min(body.implicitHeight + 76, root.height - 60)
    focus: true
    Keys.onEscapePressed: root.closeRequested()

    Panel { anchors.fill: parent }
    MouseArea { anchors.fill: parent }

    Sticker { x: 18; y: 16; text: root.title; tone: "primary" }
    CutButton {
      anchors { right: parent.right; top: parent.top; margins: 12 }
      icon: "󰅖"
      focus: true
      Accessible.name: "Close"
      onClicked: root.closeRequested()
    }

    Column {
      id: body
      anchors { left: parent.left; right: parent.right; top: parent.top; margins: 18; topMargin: 58 }
      spacing: 12
    }
  }
}
