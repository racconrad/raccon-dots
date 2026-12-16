import QtQuick

// A labelled on/off row; the whole row is the target, and Space or Enter toggles it.
Item {
  id: root

  property string label: ""
  property string hint: ""
  property bool checked: false
  signal toggled(bool checked)

  implicitHeight: hint ? 44 : 32
  activeFocusOnTab: true
  Keys.onSpacePressed: root.toggled(!root.checked)
  Keys.onReturnPressed: root.toggled(!root.checked)
  Accessible.role: Accessible.CheckBox
  Accessible.name: label
  Accessible.checked: checked

  Rectangle {
    anchors { fill: parent; margins: -4 }
    radius: 12; antialiasing: true
    color: area.containsMouse ? Qt.alpha(Theme.primary, 0.14) : "transparent"
    border.width: root.activeFocus ? 2 : 0; border.color: Theme.primary
  }

  Column {
    anchors.verticalCenter: parent.verticalCenter
    Text { text: root.label; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
    Text { visible: root.hint !== ""; text: root.hint; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
  }
  ConfigSwitch { anchors { right: parent.right; verticalCenter: parent.verticalCenter } on: root.checked }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
    onClicked: { root.forceActiveFocus(); root.toggled(!root.checked); }
  }
}
