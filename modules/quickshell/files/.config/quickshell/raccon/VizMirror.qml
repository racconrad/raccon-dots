import QtQuick

// Bars that grow both ways from a centre line.
Row {
  property var values: []
  property var colors: []
  property int barWidth: 4
  property bool active: false

  spacing: 3
  Repeater {
    model: parent.values.length
    Rectangle {
      required property int index
      width: parent.barWidth; radius: width / 2
      anchors.verticalCenter: parent.verticalCenter
      height: Math.max(3, parent.height * parent.values[index])
      color: parent.colors[index % parent.colors.length]
    }
  }
}
