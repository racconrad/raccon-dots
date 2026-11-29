import QtQuick

// Bar-style surface: flat dark paper with a hard accent shadow to the bottom right.
Item {
  id: root
  default property alias content: body.data
  property color fill: Theme.tone("paper").bg

  Rectangle {
    antialiasing: true
    x: Theme.shadowOffset; y: Theme.shadowOffset
    width: root.width; height: root.height
    radius: Theme.panelRadius
    color: Theme.shadowColor
  }

  Rectangle {
    id: body
    antialiasing: true
    anchors.fill: parent
    radius: Theme.panelRadius
    color: root.fill
  }

}
