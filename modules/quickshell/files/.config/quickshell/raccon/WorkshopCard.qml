import QtQuick

// One cut-paper block of related settings.
Rectangle {
  id: root

  property string title: ""
  property string tone: "primary"
  default property alias content: body.data

  implicitHeight: body.implicitHeight + 58
  antialiasing: true
  color: Theme.surface_container
  topLeftRadius: Theme.panelRadius + 6; bottomRightRadius: Theme.panelRadius + 6
  topRightRadius: Theme.panelRadius / 3; bottomLeftRadius: Theme.panelRadius / 3

  Rectangle {
    x: 14; y: 12; width: heading.implicitWidth + 20; height: 26
    radius: 13; antialiasing: true
    color: Theme.tone(root.tone).bg
    Text {
      id: heading
      anchors.centerIn: parent; text: root.title
      color: Theme.tone(root.tone).fg
      font { family: Theme.fontDisplay; pixelSize: 13; weight: 800; letterSpacing: 1 }
    }
  }

  Column {
    id: body
    x: 16; y: 44
    width: root.width - 32
    spacing: 12
  }
}
