import QtQuick

// The block in the middle. Its silhouette changes with every key; a 4x4 grid inside it marks one cell per key.
// A wrong password breaks the block apart and it comes back together.
// A good password builds the remaining cells before the lock opens.
Item {
  id: root

  property real size: 150
  property int count: 0
  property bool checking: false
  property bool denied: false
  property bool granted: false
  property real phase: 0
  property int built: 0
  property int chase: 0
  property real spread: 0
  readonly property var tints: [Theme.primary, Theme.secondary, Theme.tertiary]
  readonly property color tint: denied ? Theme.error : granted ? Theme.primary : count === 0 ? Theme.on_surface : tints[count % 3]

  width: size; height: size

  function disperse() { breakApart.restart(); }

  NumberAnimation on phase { from: 0; to: 1; duration: 24000; loops: Animation.Infinite; running: Theme.animations }

  onGrantedChanged: {
    built = 0;
    if (granted) { build.restart(); } else build.stop();
  }

  // One cell every 40 ms: the grid fills in order, then the block settles into a plain square.
  Timer {
    id: build
    interval: 40; repeat: true
    onTriggered: { root.built++; if (root.built >= 16) { stop(); settle.restart(); } }
  }

  Timer {
    interval: 70; repeat: true
    running: root.checking && Theme.animations
    onTriggered: root.chase = (root.chase + 1) % 16
  }

  Item {
    id: body
    anchors.centerIn: parent
    width: root.size * (1 + Math.min(root.count, 16) * 0.01)
    height: width
    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

    SequentialAnimation {
      id: settle
      NumberAnimation { target: body; property: "scale"; to: 1.12; duration: 140; easing.type: Easing.OutCubic }
      NumberAnimation { target: body; property: "scale"; to: 1; duration: 200; easing.type: Easing.InOutCubic }
    }

    // Paper layers fanned out behind the block.
    Repeater {
      model: 3
      LockShape {
        required property int index
        property real turn: root.count * (index + 1) * 30
        anchors.fill: parent
        visible: root.spread === 0
        form: root.granted ? 0 : root.count + index + 1
        rotation: turn + (3 - index) * 9 * (index % 2 ? -1 : 1) + Math.sin((root.phase * 8 + index * 0.3) * 2 * Math.PI) * 4
        color: root.denied ? Theme.error : root.tints[(root.count + index + 1) % 3]
        opacity: 0.4
        Behavior on turn { NumberAnimation { duration: 300; easing.type: Easing.InOutCubic } }
      }
    }

    LockShape {
      property real turn: root.count * 45
      anchors.fill: parent
      visible: root.spread === 0
      form: root.granted ? 0 : root.count
      rotation: root.granted ? 0 : turn
      color: root.tint
      Behavior on turn { NumberAnimation { duration: 300; easing.type: Easing.InOutCubic } }
    }

    Grid {
      anchors.centerIn: parent
      visible: root.spread === 0
      width: parent.width * 0.5; height: width
      columns: 4; spacing: width * 0.06
      readonly property real cell: (width - spacing * 3) / 4

      Repeater {
        model: 16
        Rectangle {
          id: cell
          required property int index
          readonly property bool marked: root.count > index || root.count >= 16
          readonly property bool lit: (root.granted && root.built > index) || (!root.granted && marked)
          width: parent.cell; height: width
          radius: width * 0.28
          color: lit ? (root.denied ? Theme.on_error_container : Theme.surface) : Qt.alpha(Theme.surface, 0.2)
          scale: lit ? 1 : 0.82
          Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
          Behavior on color { ColorAnimation { duration: 140 } }

          // The cell just typed pops a little; while checking, a single cell runs along the grid.
          readonly property bool current: root.count > 0 && (root.count - 1) % 16 === index
          property real pop: 0
          onCurrentChanged: if (current) popAnim.restart()
          SequentialAnimation {
            id: popAnim
            NumberAnimation { target: cell; property: "pop"; to: 1; duration: 90; easing.type: Easing.OutCubic }
            NumberAnimation { target: cell; property: "pop"; to: 0; duration: 150; easing.type: Easing.InCubic }
          }
          transform: Scale { origin.x: cell.width / 2; origin.y: cell.height / 2; xScale: 1 + cell.pop * 0.3 + (root.checking && root.chase === cell.index ? 0.25 : 0); yScale: xScale }
        }
      }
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

  SequentialAnimation {
    id: breakApart
    NumberAnimation { target: root; property: "spread"; to: 1; duration: 520; easing.type: Easing.OutCubic }
    PauseAnimation { duration: 120 }
    NumberAnimation { target: root; property: "spread"; to: 0; duration: 560; easing.type: Easing.InOutCubic }
  }
}
