import QtQuick

// A miniature screen: touch the edge where the bar should sit. gap and level preview the distance and opacity.
Item {
  id: root

  property string current: "bottom"
  property real gap: 8
  property real level: 1
  signal picked(string edge)

  readonly property var edges: ["top", "right", "bottom", "left"]
  readonly property real thickness: 9
  readonly property real inset: 4 + gap / 24 * 8

  implicitWidth: 150; implicitHeight: 92
  Accessible.role: Accessible.Grouping
  Accessible.name: "Bar position"

  Rectangle {
    anchors.fill: parent
    radius: 12; antialiasing: true
    color: Theme.surface_container_highest
    border.width: 2; border.color: Theme.outline_variant
  }

  Repeater {
    model: root.edges

    Rectangle {
      id: strip
      required property string modelData
      readonly property bool vertical: modelData === "left" || modelData === "right"
      readonly property bool active: root.current === modelData

      width: vertical ? root.thickness : parent.width - 2 * (root.inset + 14)
      height: vertical ? parent.height - 2 * (root.inset + 12) : root.thickness
      x: modelData === "left" ? root.inset : modelData === "right" ? parent.width - width - root.inset : (parent.width - width) / 2
      y: modelData === "top" ? root.inset : modelData === "bottom" ? parent.height - height - root.inset : (parent.height - height) / 2
      radius: thickness_() / 2; antialiasing: true
      color: active ? Theme.primary : (hit.containsMouse ? Qt.alpha(Theme.primary, 0.55) : Qt.alpha(Theme.on_surface_variant, 0.28))
      opacity: active ? 0.35 + 0.65 * root.level : 1
      Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }
      Behavior on x { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
      Behavior on y { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
      function thickness_() { return vertical ? width : height; }

      MouseArea {
        id: hit
        anchors { fill: parent; margins: -8 }
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: root.picked(strip.modelData)
      }
    }
  }

  Text {
    anchors.centerIn: parent
    text: root.current.charAt(0).toUpperCase() + root.current.slice(1)
    color: Theme.on_surface_variant
    font { family: Theme.fontDisplay; pixelSize: 13; weight: 700 }
  }
}
