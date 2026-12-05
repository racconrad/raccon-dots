import QtQuick

// A block whose silhouette and colour glide from one cut to the next.
Rectangle {
  id: root

  property int form: 0
  // Corner radius over width: top left, top right, bottom right, bottom left.
  readonly property var cuts: [
    [0.22, 0.22, 0.22, 0.22], [0.5, 0.5, 0.5, 0.5], [0.5, 0.12, 0.5, 0.12],
    [0.5, 0.5, 0.12, 0.5], [0.34, 0.34, 0.34, 0.34], [0.12, 0.5, 0.12, 0.5]
  ]
  readonly property var cut: cuts[form % cuts.length]
  property real a: cut[0]
  property real b: cut[1]
  property real c: cut[2]
  property real d: cut[3]

  antialiasing: true
  topLeftRadius: a * width; topRightRadius: b * width
  bottomRightRadius: c * width; bottomLeftRadius: d * width

  Behavior on a { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
  Behavior on b { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
  Behavior on c { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
  Behavior on d { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
  Behavior on color { ColorAnimation { duration: 420 } }
}
