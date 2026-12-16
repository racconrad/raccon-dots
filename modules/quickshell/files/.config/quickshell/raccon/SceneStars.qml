import QtQuick

// Three layers of stars drifting at different speeds, twinkling.
Item {
  id: root

  property bool running: true
  property real t: 0
  clip: true

  NumberAnimation on t { from: 0; to: 1; duration: 120000; loops: Animation.Infinite; running: root.running }

  readonly property var stars: {
    const list = [];
    for (let i = 0; i < 90; i++) {
      const layer = i % 3;
      list.push({ x: Math.random(), y: Math.random(), layer, size: 1 + layer * 0.9, twinkle: 2 + Math.floor(Math.random() * 5), phase: Math.random() * 6.28 });
    }
    return list;
  }

  Rectangle {
    anchors.fill: parent
    gradient: Gradient {
      GradientStop { position: 0; color: Theme.surface }
      GradientStop { position: 1; color: Qt.tint(Theme.surface, Qt.alpha(Theme.primary, 0.18)) }
    }
  }

  Repeater {
    model: root.stars
    Rectangle {
      required property var modelData
      width: modelData.size; height: modelData.size; radius: width / 2
      color: modelData.layer === 2 ? Theme.primary : Theme.on_surface
      x: ((modelData.x + root.t * (modelData.layer + 1)) % 1) * root.width
      y: modelData.y * root.height
      opacity: 0.25 + 0.15 * modelData.layer + 0.35 * (0.5 + 0.5 * Math.sin(root.t * Math.PI * 2 * modelData.twinkle + modelData.phase))
    }
  }
}
