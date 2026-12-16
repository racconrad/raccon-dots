import QtQuick
import Quickshell

// Hover tooltip for a bar piece. Fill the piece with it; it opens on the side facing the screen after a short pause.
Item {
  id: root

  property string text: ""
  readonly property var side: ({ bottom: Edges.Top, top: Edges.Bottom, left: Edges.Right, right: Edges.Left })[Theme.barPosition]
  property bool ready: false

  HoverHandler { id: hover; enabled: root.text !== "" }
  Timer { interval: 450; running: hover.hovered && root.text !== ""; onTriggered: root.ready = true }
  Connections {
    target: hover
    function onHoveredChanged() { if (!hover.hovered) root.ready = false; }
  }

  PopupWindow {
    visible: root.ready && hover.hovered && root.text !== ""
    anchor.item: root.parent
    anchor.edges: root.side
    anchor.gravity: root.side
    anchor.margins { top: 8; bottom: 8; left: 8; right: 8 }
    implicitWidth: label.implicitWidth + 24
    implicitHeight: label.implicitHeight + 16
    color: "transparent"
    mask: Region {}

    Rectangle {
      anchors.fill: parent
      radius: 12; antialiasing: true
      color: Theme.surface_container_highest
      border.width: 1; border.color: Theme.outline_variant

      Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignLeft
        color: Theme.on_surface
        font { family: Theme.fontDisplay; pixelSize: 14; weight: Font.Medium }
      }
    }
  }
}
