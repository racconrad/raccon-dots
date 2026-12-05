import QtQuick

// Slowly turning sparks around the square; each key makes them swell.
Item {
  id: root

  property real settle: 1
  property real energy: 0

  opacity: Math.max(0, Math.min(1, settle))

  Repeater {
    model: [
      { x: -0.17, y: 0.74, size: 46, spin: 28 },
      { x: 1.09, y: 0.12, size: 34, spin: -40 },
      { x: 0.47, y: -0.18, size: 24, spin: 52 },
      { x: 1.12, y: 0.82, size: 20, spin: 36 },
      { x: -0.13, y: 0.08, size: 18, spin: -48 }
    ]
    Item {
      required property int index
      required property var modelData
      x: root.width * modelData.x; y: root.height * modelData.y
      scale: 1 + root.energy * 0.7
      Spark { size: modelData.size; spin: modelData.spin; color: Theme[["primary", "tertiary", "secondary"][index % 3]] }
    }
  }
}
