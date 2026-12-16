import QtQuick

// A block whose silhouette, proportions and colour glide from one cut to the next.
Rectangle {
  id: root

  property int form: 0
  // Per form: corner radii over width (top left, top right, bottom right, bottom left), then stretch x, stretch y and an extra turn.
  readonly property var cuts: [
    [0.22, 0.22, 0.22, 0.22, 1, 1, 0], [0.5, 0.5, 0.5, 0.5, 1, 1, 0], [0.5, 0.12, 0.5, 0.12, 1, 1, 0],
    [0.5, 0.5, 0.12, 0.5, 1, 1, 0], [0.34, 0.34, 0.34, 0.34, 1, 1, 0], [0.12, 0.5, 0.12, 0.5, 1, 1, 0],
    [0.5, 0.5, 0.5, 0.5, 1.18, 0.78, 0], [0.5, 0.5, 0.5, 0.5, 0.78, 1.18, 0],
    [0.1, 0.1, 0.1, 0.1, 0.78, 0.78, 45], [0.04, 0.04, 0.04, 0.04, 1, 1, 0]
  ]
  readonly property var cut: cuts[form % cuts.length]
  property real a: cut[0]
  property real b: cut[1]
  property real c: cut[2]
  property real d: cut[3]
  property real sx: cut[4]
  property real sy: cut[5]
  property real extra: cut[6]
  readonly property int glide: 300

  antialiasing: true
  topLeftRadius: a * width; topRightRadius: b * width
  bottomRightRadius: c * width; bottomLeftRadius: d * width
  transform: [
    Scale { origin.x: root.width / 2; origin.y: root.height / 2; xScale: root.sx; yScale: root.sy },
    Rotation { origin.x: root.width / 2; origin.y: root.height / 2; angle: root.extra }
  ]

  Behavior on a { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on b { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on c { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on d { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on sx { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on sy { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on extra { NumberAnimation { duration: root.glide; easing.type: Easing.InOutCubic } }
  Behavior on color { ColorAnimation { duration: root.glide } }
}
