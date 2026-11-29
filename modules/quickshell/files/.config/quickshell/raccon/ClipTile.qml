import QtQuick

// One clipboard entry as a window of its own: text or an image thumbnail, own radii and tilt.
Item {
  id: root

  property string raw: ""
  property int entryId: 0
  property string preview: ""
  property string imagePath: ""
  property int slot: 0
  signal picked(real cx, real cy)
  property bool pinned: false
  signal removed
  signal pinToggled

  readonly property bool isImage: imagePath !== ""
  readonly property var tone: Theme.toneAt(slot)
  readonly property var shapes: [[40, 12, 12, 12], [12, 36, 12, 36], [12, 12, 40, 12], [36, 12, 36, 12]]
  readonly property var radii: shapes[slot % shapes.length]
  readonly property bool hovered: area.containsMouse || del.containsMouse || pin.containsMouse

  rotation: [-1.5, 1, -0.8, 1.6][slot % 4]

  Item {
    anchors.fill: parent
    scale: area.pressed ? 0.97 : (root.hovered ? 1.03 : 1)
    Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

    Rectangle {
      x: 6; y: 6; width: parent.width; height: parent.height; antialiasing: true; color: root.tone.shadow
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]; bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
    }
    Rectangle {
      anchors.fill: parent; antialiasing: true
      color: root.hovered ? Qt.lighter(root.tone.bg, 1.2) : root.tone.bg
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]; bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
      Behavior on color { ColorAnimation { duration: Theme.motionBase } }

      Image {
        anchors { fill: parent; margins: 8 }
        visible: root.isImage
        source: root.isImage ? "file://" + root.imagePath : ""
        fillMode: Image.PreserveAspectFit; asynchronous: true
      }
      Text {
        anchors { fill: parent; margins: 16; topMargin: 28 }
        visible: !root.isImage
        text: root.preview
        wrapMode: Text.Wrap; elide: Text.ElideRight; maximumLineCount: 6
        color: root.tone.fg
        font { family: Theme.fontDisplay; pixelSize: 15; weight: Font.DemiBold }
      }
      Text {
        x: 14; y: 6
        text: ""; color: root.tone.fg; opacity: 0.7
        font.family: Theme.iconFont; font.pixelSize: 16
      }
    }

    Row {
      anchors { right: parent.right; top: parent.top; margins: 6 }
      spacing: 4
      visible: root.hovered || root.pinned

      Rectangle {
        width: 26; height: 26; radius: 13; antialiasing: true
        color: root.pinned || pin.containsMouse ? Theme.tone("primary").bg : Qt.alpha(Theme.surface, 0.6)
        Text {
          anchors.centerIn: parent; text: root.pinned ? "\uebb1" : "\uebb2"
          color: root.pinned || pin.containsMouse ? Theme.tone("primary").fg : Theme.on_surface
          font.family: Theme.iconFont; font.pixelSize: 15
        }
        MouseArea { id: pin; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.pinToggled() }
      }
      Rectangle {
        width: 26; height: 26; radius: 13; antialiasing: true; visible: root.hovered
        color: del.containsMouse ? Theme.tone("error").bg : Qt.alpha(Theme.surface, 0.6)
        Text { anchors.centerIn: parent; text: "\uebca"; color: del.containsMouse ? Theme.tone("error").fg : Theme.on_surface; font.family: Theme.iconFont; font.pixelSize: 15 }
        MouseArea { id: del; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.removed() }
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; z: -1
    onClicked: { const p = root.mapToItem(null, width / 2, height / 2); root.picked(p.x, p.y); }
  }
}
