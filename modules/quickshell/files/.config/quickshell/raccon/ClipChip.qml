import QtQuick

// Small pill used as a filter or quick action in the picker headers.
Rectangle {
  id: root
  property string icon: ""
  property string text: ""
  property bool active: false
  property string tone: "primary"
  signal clicked

  readonly property var colors: Theme.tone(tone)

  implicitWidth: row.width + 28
  implicitHeight: 38
  radius: height / 2
  antialiasing: true
  color: active ? colors.bg : (area.containsMouse ? Theme.surface_container_highest : Qt.alpha(Theme.surface_container_high, 0.9))
  scale: area.pressed ? 0.96 : 1
  Behavior on color { ColorAnimation { duration: Theme.motionFast } }
  Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 7
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.icon; color: root.active ? root.colors.fg : Theme.on_surface
      font.family: Theme.iconFont; font.pixelSize: 17
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.text; color: root.active ? root.colors.fg : Theme.on_surface
      font { family: Theme.fontDisplay; pixelSize: 14; weight: 700 }
    }
  }

  MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
