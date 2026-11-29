import QtQuick

// One stamped chit per typed character. The glyphs are random, so the row never spells the password.
Item {
  id: root

  property int count: 0
  property bool falling: false
  readonly property var glyphs: ["★", "✦", "✿", "♥", "☻", "♣", "✚", "◆"]
  readonly property var tones: ["primary", "secondary", "tertiary"]
  readonly property real size: 56
  readonly property real step: Math.min(size + 6, (width - size) / Math.max(1, count - 1))

  height: size + 8

  Repeater {
    model: root.count
    Item {
      id: chit
      required property int index
      readonly property var tone: Theme.tone(root.tones[index % 3])
      readonly property real total: (root.count - 1) * root.step + root.size
      width: root.size; height: root.size
      x: (root.width - total) / 2 + index * root.step
      y: root.falling ? 520 : 0
      opacity: root.falling ? 0 : 1
      rotation: ((index * 37) % 17) - 8
      scale: 0
      Component.onCompleted: scale = 1

      Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
      Behavior on y { NumberAnimation { duration: 420 + index * 25; easing.type: Easing.InQuad } }
      Behavior on opacity { NumberAnimation { duration: 480 } }

      Rectangle {
        x: 4; y: 4; width: parent.width; height: parent.height; radius: 14
        color: Theme.shadowColor
      }
      Rectangle {
        anchors.fill: parent; radius: 14
        color: chit.tone.bg
        border.width: 2; border.color: Theme.ink
        Text {
          anchors.centerIn: parent
          text: root.glyphs[(index * 5 + 3) % root.glyphs.length]
          color: chit.tone.fg
          font.pixelSize: 26
        }
      }
    }
  }
}
