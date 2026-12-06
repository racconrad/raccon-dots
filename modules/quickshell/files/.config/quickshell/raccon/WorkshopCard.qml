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

  Sticker { x: 14; y: 12; text: root.title; tone: root.tone }

  Column {
    id: body
    x: 16; y: 44
    width: root.width - 32
    spacing: 12
  }
}
