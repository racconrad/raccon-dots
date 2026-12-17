import QtQuick

// One soft disc that swells with the overall energy.
Item {
  property var values: []
  property var colors: []
  property int barWidth: 4
  property bool active: false
  readonly property real level: values.length ? values.reduce((a, b) => a + b, 0) / values.length : 0

  implicitWidth: height
  Rectangle {
    anchors.centerIn: parent
    width: Math.max(4, parent.height * (0.3 + 0.7 * parent.level)); height: width; radius: width / 2
    color: parent.colors[0]
    opacity: 0.55 + 0.45 * parent.level
  }
}
