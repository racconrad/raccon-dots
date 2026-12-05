import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root
  property string label: ""
  property string value: ""
  spacing: 12

  Text {
    Layout.preferredWidth: 96; Layout.alignment: Qt.AlignTop
    text: root.label; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
  }
  Text {
    Layout.fillWidth: true
    text: root.value; textFormat: Text.PlainText; wrapMode: Text.Wrap
    color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: Font.DemiBold }
  }
}
