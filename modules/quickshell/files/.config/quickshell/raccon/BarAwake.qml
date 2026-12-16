import QtQuick
import Quickshell
import Quickshell.Wayland

// Keeps the screen from sleeping while it is on.
Paper {
  id: root

  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  IdleInhibitor { id: inhibitor; enabled: false }

  width: 30
  height: 30
  implicitWidth: width
  implicitHeight: height
  tip: inhibitor.enabled ? "Screen stays awake\nClick to allow sleep" : "Keep the screen awake\nClick to turn on"
  fill: inhibitor.enabled ? primaryColors.bg : paperColors.bg
  ink: Theme.ink
  shadowColor: "transparent"
  border: 0
  radius: 15
  bare: !inhibitor.enabled
  tilt: 0

  Text {
    anchors.centerIn: parent
    text: String.fromCodePoint(inhibitor.enabled ? 0xf0176 : 0xf06ca)
    font.family: Theme.fontMono
    font.pixelSize: 17
    color: inhibitor.enabled ? root.primaryColors.fg : root.paperColors.fg
  }
  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: inhibitor.enabled = !inhibitor.enabled
  }
}
