import QtQuick

// Scrolling caution tape. The text repeats and slides one repeat per loop, so the seam never shows.
Item {
  id: root

  property string text: "LOCKED  ✦  HANDS OFF  ✦  RACCON  ✦  "
  property color tint: Theme.tertiary
  property int loopMs: 36000
  property real tilt: -7

  height: 44
  rotation: tilt
  transformOrigin: Item.Center

  Rectangle {
    anchors.fill: parent
    color: root.tint
    border.width: 3
    border.color: Theme.ink
  }

  Item {
    anchors { fill: parent; topMargin: 3; bottomMargin: 3 }
    clip: true

    Row {
      id: strip
      Repeater {
        model: Math.ceil(root.width / Math.max(1, unit.implicitWidth)) + 2
        Text {
          text: root.text
          color: Theme.ink
          font { family: Theme.fontDisplay; pixelSize: 24; weight: 900; letterSpacing: 3 }
          anchors.verticalCenter: parent.verticalCenter
        }
      }
      NumberAnimation on x {
        from: 0; to: -unit.implicitWidth
        duration: root.loopMs
        loops: Animation.Infinite
        running: Theme.animations && root.visible
      }
    }
    // Measures one repeat; kept out of the row so the animation target is stable.
    Text { id: unit; visible: false; text: root.text; font { family: Theme.fontDisplay; pixelSize: 24; weight: 900; letterSpacing: 3 } }
  }
}
