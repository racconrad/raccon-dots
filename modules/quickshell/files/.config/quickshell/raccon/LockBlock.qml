import QtQuick

// The block in the middle: each key throws shards that merge into it, a wrong password breaks it apart.
Item {
  id: root

  property real size: 120
  property real phase: 0
  property real energy: 0
  property int count: 0
  property bool checking: false
  property real spread: 0
  property int last: 0
  readonly property var tints: [Theme.primary, Theme.secondary, Theme.tertiary]
  readonly property color tint: spread > 0 ? Theme.error : count === 0 ? Theme.on_surface : tints[count % 3]

  width: size; height: size

  function disperse() { breakApart.restart(); }

  onCountChanged: {
    if (count > last) {
      for (let i = 0; i < 3; i++) shards.itemAt((count * 3 + i) % shards.count).fly(count * 3 + i);
    }
    last = count;
  }

  Item {
    id: body
    anchors.centerIn: parent
    width: root.size * (1 + Math.min(root.count, 20) * 0.016)
    height: width
    scale: 1 + root.energy * 0.12
    Behavior on width { NumberAnimation { duration: 460; easing.type: Easing.OutCubic } }

    // Paper layers fanned out behind the block.
    Repeater {
      model: 3
      LockShape {
        required property int index
        property real turn: root.count * (index + 1) * 30
        anchors.fill: parent
        visible: root.spread === 0
        form: root.count + index + 1
        rotation: turn + (3 - index) * (9 + root.energy * 16) * (index % 2 ? -1 : 1) + Math.sin((root.phase * 8 + index * 0.3) * 2 * Math.PI) * 5
        color: root.tints[(root.count + index + 1) % 3]
        opacity: 0.45
        Behavior on turn { NumberAnimation { duration: 620; easing.type: Easing.InOutCubic } }
      }
    }

    // Shapes are picked by position, never by what was typed.
    LockShape {
      property real turn: root.count * 45
      anchors.fill: parent
      visible: root.spread === 0
      form: root.count
      rotation: turn
      color: root.tint
      Behavior on turn { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
    }

    LockShape {
      property real turn: root.count * -90
      anchors.centerIn: parent
      width: body.width * (0.42 + root.energy * 0.14); height: width
      visible: root.spread === 0
      form: root.count + 2
      rotation: turn + root.phase * 2880
      color: root.tints[(root.count + 2) % 3]
      Behavior on turn { NumberAnimation { duration: 680; easing.type: Easing.InOutCubic } }
    }

    // The same block cut in sixteen, shown only while it is apart.
    Repeater {
      model: 16
      Rectangle {
        required property int index
        readonly property int col: index % 4
        readonly property int row: Math.floor(index / 4)
        readonly property real cell: body.width / 4
        visible: root.spread > 0
        width: cell + 0.5; height: width
        radius: cell * 0.3 * root.spread
        x: col * cell + root.spread * cell * ((col - 1.5) * 2.4 + ((index * 53) % 11 - 5) * 0.35)
        y: row * cell + root.spread * cell * ((row - 1.5) * 2.4 + ((index * 29) % 11 - 5) * 0.35)
        rotation: root.spread * ((index * 71) % 360 - 180)
        color: index % 3 === 0 ? Theme.on_surface : index % 3 === 1 ? Theme.error : Theme.tertiary
      }
    }
  }

  // A pool is enough: a shard lands long before its slot comes round again.
  Repeater {
    id: shards
    model: 18
    Rectangle {
      id: shard
      property int seed: 0
      property real t: 1
      readonly property real far: (1 - t) * root.size * (3 + seed % 3)
      function fly(n) { seed = n; flight.restart(); }
      width: root.size * (0.16 + (seed % 3) * 0.06); height: width
      radius: width * (seed % 2 ? 0.5 : 0.2)
      x: (root.width - width) / 2 + Math.cos(seed * 2.4 + (1 - t) * 1.6) * far
      y: (root.height - height) / 2 + Math.sin(seed * 2.4 + (1 - t) * 1.6) * far
      rotation: (1 - t) * 360
      color: root.tints[seed % 3]
      visible: t < 1
      opacity: Math.min(1, t * 3)
      NumberAnimation { id: flight; target: shard; property: "t"; from: 0; to: 1; duration: 560; easing.type: Easing.InOutCubic }
    }
  }

  SequentialAnimation {
    id: breakApart
    NumberAnimation { target: root; property: "spread"; to: 1; duration: 520; easing.type: Easing.OutCubic }
    PauseAnimation { duration: 120 }
    NumberAnimation { target: root; property: "spread"; to: 0; duration: 560; easing.type: Easing.InOutCubic }
  }

  // Quarter turns while the password is being checked.
  NumberAnimation {
    target: body; property: "rotation"
    from: 0; to: 90; duration: 560; easing.type: Easing.InOutSine
    loops: Animation.Infinite
    running: root.checking && Theme.animations
    onRunningChanged: if (!running) body.rotation = 0
  }
}
