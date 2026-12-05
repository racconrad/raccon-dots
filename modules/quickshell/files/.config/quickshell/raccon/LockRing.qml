import QtQuick

// A soft ring around the block plus one small dot per typed key travelling an ellipse around it.
Item {
  id: root

  property real size: 90
  property real phase: 0
  property real energy: 0
  property real spread: 0
  property int count: 0
  property bool checking: false
  property real whirl: 0
  readonly property var tints: [Theme.primary, Theme.secondary, Theme.tertiary]

  function hit(key) { waves.itemAt(key % waves.count).fire(key); }

  NumberAnimation on whirl { from: 0; to: 360; duration: 900; loops: Animation.Infinite; running: root.checking && Theme.animations }

  Rectangle {
    anchors.centerIn: parent
    width: root.size * (1.62 + root.energy * 0.18 + root.spread * 0.6)
    height: width
    radius: width * 0.26
    rotation: root.phase * 1440 + root.energy * 30 + root.whirl
    color: "transparent"
    border.width: 3
    border.color: root.spread > 0 ? Theme.error : Qt.alpha(Theme.primary, 0.7)
  }

  // A fixed pool, so a new dot slides in while the others make room.
  Repeater {
    model: 20
    Rectangle {
      required property int index
      readonly property int shown: Math.min(root.count, 20)
      readonly property bool used: index < shown
      property real slot: used ? index / shown : 1
      property real presence: used ? 1 : 0
      readonly property real angle: (slot + root.phase * 5) * 2 * Math.PI
      readonly property real far: 1 + root.energy * 0.1 + root.spread * 0.7
      width: 13; height: width; radius: index % 2 ? width / 2 : 4
      x: root.width / 2 + Math.cos(angle) * root.size * 1.42 * far - width / 2
      y: root.height / 2 + Math.sin(angle) * root.size * 1.42 * far - height / 2
      rotation: root.phase * 3600 + index * 30
      visible: presence > 0.01
      scale: presence
      opacity: Math.min(1, presence) * (1 - root.spread)
      color: root.tints[index % 3]
      Behavior on slot { NumberAnimation { duration: 600; easing.type: Easing.InOutCubic } }
      Behavior on presence { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }
    }
  }

  Repeater {
    id: waves
    model: 7
    Rectangle {
      id: wave
      property int seed: 0
      property real t: 1
      function fire(key) { seed = key; ripple.restart(); }
      anchors.centerIn: parent
      width: root.size * (1.1 + t * 2.4); height: width
      radius: width * 0.26
      rotation: seed * 19 + t * 40
      visible: t < 1
      opacity: (1 - t) * 0.8
      color: "transparent"
      border.width: 6 * (1 - t) + 1
      border.color: root.tints[seed % 3]
      NumberAnimation { id: ripple; target: wave; property: "t"; from: 0; to: 1; duration: 980; easing.type: Easing.OutQuart }
    }
  }
}
