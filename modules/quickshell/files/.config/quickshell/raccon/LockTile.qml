import QtQuick

// One window of the lock mosaic, cut like the session menu: tone fill, its own corners and a hard coloured shadow.
Item {
  id: root

  property string tone: "primary"
  property var radii: [14, 14, 14, 14]
  property real settle: 1
  property real spread: 0
  property real phase: 0
  property int order: 0
  // Direction the tile arrives from, and drifts toward on a wrong password.
  property point away: Qt.point(0, 0)
  readonly property var colors: Theme.tone(tone)
  readonly property real drift: spread * 34 + (1 - settle) * 220
  default property alias content: body.data

  rotation: spread * (order % 2 ? 4 : -4)
  opacity: Math.max(0, Math.min(1, settle))
  transform: Translate {
    x: root.away.x * root.drift
    y: root.away.y * root.drift + Math.sin((root.phase * 6 + root.order * 0.27) * 2 * Math.PI) * 3
  }

  Rectangle {
    x: 9; y: 9; width: parent.width; height: parent.height
    color: root.colors.shadow
    opacity: 0.8
    topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]
    bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
  }

  Rectangle {
    id: body
    anchors.fill: parent
    antialiasing: true
    color: root.colors.bg
    Behavior on color { ColorAnimation { duration: Theme.motionBase } }
    topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]
    bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
  }
}
