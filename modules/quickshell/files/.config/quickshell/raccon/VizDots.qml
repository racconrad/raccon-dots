import QtQuick

// Columns of square dots that light up from the bottom.
Row {
  id: root
  property var values: []
  property var colors: []
  property int barWidth: 4
  property bool active: false
  readonly property int rows: 6

  spacing: 3
  Repeater {
    model: root.values.length
    Column {
      required property int index
      anchors.bottom: parent.bottom
      spacing: 2
      Repeater {
        model: root.rows
        Rectangle {
          required property int index
          readonly property int column: parent.index
          width: root.barWidth; height: Math.max(2, (root.height - 2 * (root.rows - 1)) / root.rows)
          color: root.colors[column % root.colors.length]
          opacity: root.rows - 1 - index < Math.round(root.values[column] * root.rows) ? 1 : 0.14
        }
      }
    }
  }
}
