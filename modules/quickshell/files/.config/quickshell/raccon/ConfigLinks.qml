import QtQuick
import Quickshell

// Shortcuts to the full screens the menu does not hold.
Row {
  id: root
  spacing: 6

  readonly property var screens: [
    { label: "About", name: "about", icon: 0xf02fc },
    { label: "System", name: "system", icon: 0xf0493 },
    { label: "Lyrics", name: "lyrics", icon: 0xf09a8 },
    { label: "Workshop", name: "workshop", icon: 0xf05b7 }
  ]
  function glyph(codepoint) { return String.fromCodePoint(codepoint); }
  function run(args) { Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call"].concat(args)); }
  readonly property real cell: (width - spacing * (root.screens.length - 1)) / root.screens.length

  Repeater {
    model: root.screens

    Rectangle {
      id: dest
      required property var modelData
      width: parent.cell; height: 52
      radius: 14; antialiasing: true
      color: area.containsMouse ? Qt.alpha(Theme.primary, 0.2) : Theme.surface_container_highest
      Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }

      Column {
        anchors.centerIn: parent; spacing: 1
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: root.glyph(dest.modelData.icon); color: Theme.primary
          font { family: Theme.fontMono; pixelSize: 18 }
        }
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: dest.modelData.label; color: Theme.on_surface
          font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.DemiBold }
        }
      }

      MouseArea {
        id: area
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: { root.run(["extras", "open", dest.modelData.name]); root.run(["raccon", "close", "menu"]); }
      }
    }
  }
}
