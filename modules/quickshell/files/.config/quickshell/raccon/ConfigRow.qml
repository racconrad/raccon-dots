import QtQuick
import QtQuick.Layouts

// One preference: name, current state and the button that changes it.
RowLayout {
  id: root
  property string label: ""
  property string state_: ""
  property string icon: ""
  property bool on: false
  signal triggered
  spacing: 10

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 0
    Text { Layout.fillWidth: true; text: root.label; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
    Text { text: root.state_; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 11 } }
  }
  CutButton {
    Layout.preferredWidth: 38; Layout.preferredHeight: 32
    icon: root.icon; active: root.on; tone: root.on ? "primary" : "paper"
    Accessible.name: root.label + ": " + root.state_
    onClicked: root.triggered()
  }
}
