import QtQuick

// The pane behind the block: a faint tint and a hairline edge, nothing that competes with the wallpaper.
Item {
  id: root

  property string tone: "paper"
  property var radii: [14, 14, 14, 14]
  property real settle: 1
  readonly property var colors: Theme.tone(tone)
  default property alias content: body.data

  opacity: Math.max(0, Math.min(1, settle))
  transform: Translate { y: (1 - root.settle) * 48 }

  Rectangle {
    id: body
    anchors.fill: parent
    antialiasing: true
    color: Qt.alpha(root.colors.bg, 0.28)
    border { width: 1; color: Qt.alpha(Theme.on_surface, 0.1) }
    topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]
    bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
  }
}
