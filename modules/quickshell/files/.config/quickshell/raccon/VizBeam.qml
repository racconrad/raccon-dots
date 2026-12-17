import QtQuick

// Thin beams of light: a line that fades out towards its tip, with a bright cap.
Row {
  property var values: []
  property var colors: []
  property int barWidth: 4
  property bool active: false

  spacing: 5
  Repeater {
    model: parent.values.length
    Item {
      required property int index
      readonly property color tone: parent.colors[index % parent.colors.length]
      width: Math.max(2, parent.barWidth / 2); height: parent.height
      Rectangle {
        anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
        width: parent.width; height: Math.max(3, parent.height * parent.parent.values[index])
        radius: width / 2
        gradient: Gradient {
          GradientStop { position: 0; color: parent.parent.tone }
          GradientStop { position: 1; color: Qt.alpha(parent.parent.tone, 0.15) }
        }
      }
    }
  }
}
