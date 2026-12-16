import QtQuick

// Thin streaks falling at a slant over a dim gradient.
Item {
  id: root

  property bool running: true
  property real t: 0
  clip: true

  NumberAnimation on t { from: 0; to: 1; duration: 6000; loops: Animation.Infinite; running: root.running }

  readonly property var drops: {
    const list = [];
    for (let i = 0; i < 70; i++)
      list.push({ x: Math.random(), y: Math.random(), length: 22 + Math.random() * 40, laps: 1 + (i % 3), alpha: 0.12 + Math.random() * 0.25 });
    return list;
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.surface }
      GradientStop { position: 1; color: Qt.tint(Theme.surface, Qt.alpha(Theme.tertiary, 0.2)) }
    }
  }

  Repeater {
    model: root.drops
    Rectangle {
      required property var modelData
      width: 1.5; height: modelData.length
      radius: 1
      rotation: 12
      color: Theme.on_surface_variant
      opacity: modelData.alpha
      x: modelData.x * root.width
      y: (((modelData.y + root.t * modelData.laps) % 1) * 1.3 - 0.15) * root.height
    }
  }
}
