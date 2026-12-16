import QtQuick
import QtQuick.Shapes

// Soft colour fields from the palette drifting on a slow loop.
Item {
  id: root

  property bool running: true
  property real t: 0
  clip: true

  NumberAnimation on t { from: 0; to: Math.PI * 2; duration: 90000; loops: Animation.Infinite; running: root.running }

  Rectangle { anchors.fill: parent; color: Theme.surface }

  // Whole-number speeds keep the loop seamless.
  readonly property var fields: [
    { tone: "primary", x: 0.28, y: 0.35, dx: 0.16, dy: 0.12, speed: 1, phase: 0.0, size: 0.62 },
    { tone: "tertiary", x: 0.72, y: 0.3, dx: 0.14, dy: 0.18, speed: 2, phase: 2.1, size: 0.5 },
    { tone: "secondary", x: 0.5, y: 0.78, dx: 0.2, dy: 0.1, speed: 1, phase: 4.2, size: 0.58 },
    { tone: "primary", x: 0.85, y: 0.8, dx: 0.1, dy: 0.14, speed: 3, phase: 1.0, size: 0.4 }
  ]

  Repeater {
    model: root.fields
    Shape {
      id: field
      required property var modelData
      readonly property real r: Math.max(root.width, root.height) * modelData.size
      readonly property color tint: Theme[modelData.tone]
      width: r * 2; height: r * 2
      x: root.width * (modelData.x + modelData.dx * Math.sin(root.t * modelData.speed + modelData.phase)) - r
      y: root.height * (modelData.y + modelData.dy * Math.cos(root.t * modelData.speed + modelData.phase)) - r
      ShapePath {
        strokeColor: "transparent"
        fillGradient: RadialGradient {
          centerX: field.r; centerY: field.r; centerRadius: field.r
          focalX: field.r; focalY: field.r
          GradientStop { position: 0; color: Qt.alpha(field.tint, 0.7) }
          GradientStop { position: 1; color: Qt.alpha(field.tint, 0) }
        }
        startX: 0; startY: 0
        PathLine { x: field.width; y: 0 }
        PathLine { x: field.width; y: field.height }
        PathLine { x: 0; y: field.height }
        PathLine { x: 0; y: 0 }
      }
    }
  }
}
