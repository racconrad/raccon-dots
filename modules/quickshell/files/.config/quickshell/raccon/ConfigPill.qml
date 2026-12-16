import QtQuick

// One option of a selector: filled with the primary colour while active.
Rectangle {
  id: root

  property string text: ""
  property bool active: false
  property color rest: "transparent"
  signal clicked

  implicitWidth: label.implicitWidth + 22; implicitHeight: 28
  radius: height / 2; antialiasing: true
  color: active ? Theme.primary : (area.containsMouse ? Qt.alpha(Theme.primary, 0.22) : rest)
  Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }
  activeFocusOnTab: true
  border.width: activeFocus ? 2 : 0; border.color: Theme.on_surface
  Keys.onReturnPressed: root.clicked()
  Keys.onSpacePressed: root.clicked()
  Accessible.role: Accessible.RadioButton
  Accessible.name: text
  Accessible.checked: active

  Text {
    id: label
    anchors.centerIn: parent
    text: root.text
    color: root.active ? Theme.on_primary : Theme.on_surface
    font { family: Theme.fontDisplay; pixelSize: 13; weight: root.active ? Font.ExtraBold : Font.Medium }
  }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
    onClicked: { root.forceActiveFocus(); root.clicked(); }
  }
}
