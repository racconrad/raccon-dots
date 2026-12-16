import QtQuick

// Load history as bars, newest on the right; older ones fade.
Item {
  id: root

  property var values: []
  property int count: 12
  property real gap: 2
  property color accent: Theme.primary
  readonly property real bar: (width - gap * (count - 1)) / count

  Repeater {
    model: root.count

    Rectangle {
      required property int index
      readonly property int value: root.values[root.values.length - root.count + index] ?? 0
      x: index * (root.bar + root.gap)
      width: root.bar
      height: Math.max(width, root.height * value / 100)
      anchors.bottom: parent.bottom
      radius: width / 2; antialiasing: true
      color: value >= 85 ? Theme.error : root.accent
      opacity: 0.35 + 0.65 * (index + 1) / root.count
      Behavior on height { enabled: Theme.animations; NumberAnimation { duration: 600; easing.type: Easing.OutBack; easing.overshoot: 2 } }
    }
  }
}
