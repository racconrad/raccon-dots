import QtQuick
import QtQuick.Shapes

// Raccoon bandit mask whose eyes show what the lock screen is doing.
// mood: idle (sleepy, blinks) | typing (wide, looks down at the field) | scan (darting while PAM checks)
//       | denied (X eyes) | asleep (closed)
Item {
  id: root

  property string mood: "idle"
  property int keys: 0
  readonly property real k: Math.max(width, 100) / 100
  height: 38 * k

  readonly property color maskColor: Qt.darker(Theme.surface, 1.9)
  property bool blinking: false
  property bool flip: false

  readonly property real openness: blinking ? 0.06
    : mood === "asleep" ? 0.04
    : mood === "idle" ? 0.55
    : mood === "denied" ? 0.9 : 1
  // Pupil look direction, -1..1. A key press nudges it, so typing makes the eyes dart.
  readonly property real lookX: mood === "scan" ? (flip ? 1 : -1) : (mood === "typing" ? Math.sin(keys * 1.9) * 0.7 : 0)
  readonly property real lookY: mood === "idle" || mood === "typing" ? 0.7 : 0

  Timer { interval: 3800; running: root.mood === "idle" || root.mood === "typing"; repeat: true; onTriggered: root.blinking = true }
  Timer { interval: 140; running: root.blinking; onTriggered: root.blinking = false }
  Timer { interval: 170; running: root.mood === "scan"; repeat: true; onTriggered: root.flip = !root.flip }

  component Layer: Shape {
    id: plate
    property color fill
    property color line: "transparent"
    width: 100; height: 38
    scale: root.k
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      fillColor: plate.fill
      strokeColor: plate.line
      strokeWidth: Math.min(3.2 / root.k, 3.2)
      joinStyle: ShapePath.RoundJoin
      PathSvg { path: "M 2 14 C 14 3, 34 6, 50 12 C 66 6, 86 3, 98 14 C 101 27, 90 35, 77 34 C 66 33, 59 26, 50 26 C 41 26, 34 33, 23 34 C 10 35, -1 27, 2 14 Z" }
    }
  }

  // Built only once the width is known: a scaled Shape created at zero size never draws.
  Loader {
    active: root.width >= 100
    sourceComponent: Item {
      Layer { x: Theme.shadowOffset * 1.6; y: Theme.shadowOffset * 1.6; fill: Theme.primary_container }
      Layer { fill: root.maskColor; line: Theme.tertiary }
    }
  }

  component Eye: Item {
    id: eye
    property real cx
    width: 25 * root.k
    height: 16 * root.k
    x: cx * root.k - width / 2
    y: 21 * root.k - height / 2

    Rectangle {
      anchors.fill: parent
      radius: height / 2
      color: Theme.on_surface
      border.width: 2
      border.color: root.maskColor
    }
    Rectangle {
      id: pupil
      readonly property real size: 8.5 * root.k
      width: size; height: size; radius: size / 2
      color: Theme.surface
      x: (eye.width - size) / 2 + root.lookX * (eye.width - size) * 0.42
      y: (eye.height - size) / 2 + root.lookY * (eye.height - size) * 0.35
      visible: root.mood !== "denied"
      Behavior on x { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
      Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
      Rectangle { width: parent.width * 0.3; height: width; radius: width / 2; x: parent.width * 0.55; y: parent.height * 0.18; color: Theme.on_surface }
    }
    // Lid: same colour as the mask, so it reads as the mask closing over the eye.
    Rectangle {
      width: parent.width + 4; x: -2
      height: (parent.height + 2) * (1 - root.openness)
      y: -1
      color: root.maskColor
      Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }
    Repeater {
      model: [45, -45]
      Rectangle {
        required property int modelData
        anchors.centerIn: parent
        width: eye.height * 0.95; height: eye.height * 0.16; radius: height / 2
        rotation: modelData
        color: Theme.error
        opacity: root.mood === "denied" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 80 } }
      }
    }
  }

  Eye { cx: 27 }
  Eye { cx: 73 }
}
