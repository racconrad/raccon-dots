import QtQuick

Item {
  id: root

  property string label: ""
  property bool checked: false
  signal toggled(bool checked)

  implicitHeight: 32

  Text { anchors.verticalCenter: parent.verticalCenter; text: root.label; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
  CutButton {
    anchors.right: parent.right
    width: 60; height: 30
    text: root.checked ? "On" : "Off"
    active: root.checked
    tone: root.checked ? "primary" : "paper"
    Accessible.name: root.label + ": " + text
    onClicked: root.toggled(!root.checked)
  }
}
