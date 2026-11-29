import QtQuick

// A saved desktop profile as a window of the mosaic: wallpaper still, name and its three settings.
Item {
  id: root

  property var profile: ({})
  property int slot: 0
  property bool armed: false
  signal picked(real cx, real cy)
  signal removed

  readonly property var tone: Theme.toneAt(slot)
  readonly property var shapes: [[44, 12, 12, 12], [12, 40, 12, 40], [12, 12, 44, 12], [40, 12, 40, 12]]
  readonly property var radii: shapes[slot % shapes.length]
  readonly property bool still: /\.(png|jpe?g|webp)$/i.test(profile.wallpaper ?? "")
  readonly property bool hovered: area.containsMouse || del.containsMouse

  rotation: [-1.5, 1.2, -0.8, 1.6][slot % 4]

  Item {
    anchors.fill: parent
    scale: area.pressed ? 0.97 : (root.hovered ? 1.03 : 1)
    Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

    Rectangle {
      x: 6; y: 6; width: parent.width; height: parent.height; antialiasing: true; color: root.tone.shadow
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]; bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
    }
    Rectangle {
      anchors.fill: parent; antialiasing: true; color: root.tone.bg
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]; bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]

      Image {
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        height: parent.height * 0.5
        visible: root.still
        source: root.still ? "file://" + root.profile.wallpaper : ""
        sourceSize.width: 400; fillMode: Image.PreserveAspectCrop; asynchronous: true
      }
      Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 16; bottomMargin: 12 }
        spacing: 2
        Text {
          width: parent.width; elide: Text.ElideRight; text: root.profile.name ?? ""; color: root.tone.fg
          font { family: Theme.fontDisplay; pixelSize: 24; weight: 800 }
        }
        Text {
          width: parent.width; elide: Text.ElideRight; color: root.tone.fg; opacity: 0.8
          text: [root.profile.power, root.profile.display, (root.profile.scheme ?? "").replace("scheme-", "")].filter(s => s).join(" / ")
          font { family: Theme.fontDisplay; pixelSize: 12; weight: Font.DemiBold }
        }
      }
    }

    Rectangle {
      width: root.armed ? 74 : 26; height: 26; radius: 13; antialiasing: true
      anchors { right: parent.right; top: parent.top; margins: 8 }
      visible: root.hovered || root.armed
      color: root.armed || del.containsMouse ? Theme.tone("error").bg : Qt.alpha(Theme.surface, 0.6)
      Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
      Text {
        anchors.centerIn: parent
        text: root.armed ? "Confirm" : ""
        color: root.armed || del.containsMouse ? Theme.tone("error").fg : Theme.on_surface
        font { family: root.armed ? Theme.fontDisplay : Theme.iconFont; pixelSize: root.armed ? 12 : 15; weight: 800 }
      }
      MouseArea { id: del; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.removed() }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; z: -1
    onClicked: { const p = root.mapToItem(null, width / 2, height / 2); root.picked(p.x, p.y); }
  }
}
