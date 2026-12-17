import QtQuick
import Quickshell

// One result: the app icon (or a glyph), its name, a short detail and what kind of result it is.
Rectangle {
  id: row
  required property var modelData
  required property int index
  property bool selected: false
  property bool armed: false
  signal clicked

  readonly property string icon: modelData.entry && modelData.entry.icon ? Quickshell.iconPath(modelData.entry.icon, true) : ""

  height: 48; radius: 14
  color: selected ? Theme.primary_container : (area.containsMouse ? Theme.surface_container_high : "transparent")
  Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }

  Item {
    id: badge
    x: 10; width: 30; height: 30; anchors.verticalCenter: parent.verticalCenter
    Image { anchors.fill: parent; visible: row.icon !== ""; source: row.icon; sourceSize: Qt.size(60, 60); asynchronous: true }
    Text { anchors.centerIn: parent; visible: row.icon === ""; text: row.modelData.glyph; color: Theme.primary; font { family: Theme.fontMono; pixelSize: 20 } }
  }
  Column {
    anchors { left: badge.right; leftMargin: 12; right: kind.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
    Text {
      width: parent.width; elide: Text.ElideRight; text: row.modelData.title
      color: row.selected ? Theme.on_primary_container : Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 15; weight: Font.DemiBold }
    }
    Text {
      width: parent.width; elide: Text.ElideRight; visible: text !== ""
      text: row.armed ? "Press Enter again to confirm" : row.modelData.detail
      color: row.armed ? Theme.error : Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 11 }
    }
  }
  Text {
    id: kind
    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
    text: row.modelData.kind.toUpperCase(); color: Theme.on_surface_variant; opacity: 0.7
    font { family: Theme.fontTag; pixelSize: 10; weight: Font.Bold; letterSpacing: 1 }
  }
  MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: row.clicked() }
}
