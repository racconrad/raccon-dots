import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root
  property string label: ""
  property string value: ""
  property real fraction: 0
  spacing: 12

  Text {
    Layout.preferredWidth: 96
    text: root.label; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
  }
  Rectangle {
    Layout.fillWidth: true; Layout.preferredHeight: 10
    radius: 5; color: Theme.surface_container_highest
    Rectangle {
      width: parent.width * Math.max(0, Math.min(1, root.fraction)); height: parent.height; radius: 5
      color: root.fraction > 0.9 ? Theme.error : Theme.primary
    }
  }
  Text {
    Layout.preferredWidth: 110; horizontalAlignment: Text.AlignRight
    text: root.value; color: Theme.on_surface; font { family: Theme.fontMono; pixelSize: 12 }
  }
}
