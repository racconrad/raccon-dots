import QtQuick
import QtQuick.Controls as Controls

// One window of an asymmetric mosaic: its own corner radii, tilt and hard shadow, filled with its tone.
Item {
  id: root

  property string icon: ""
  property string iconFont: Theme.iconFont
  property string title: ""
  property string tone: "primary"
  property bool danger: false
  property bool armed: false
  // Corner radii: top left, top right, bottom right, bottom left.
  property var radii: [14, 14, 14, 14]
  property real tilt: 0
  // The tile was not chosen: it drops away and fades while the chosen one celebrates.
  property bool scatter: false
  signal triggered

  readonly property bool hovered: area.containsMouse
  readonly property var colors: Theme.tone(armed && danger ? "error" : tone)
  readonly property bool small: height < 100

  rotation: tilt
  activeFocusOnTab: true
  Keys.onReturnPressed: event => { if (!event.isAutoRepeat) triggered(); }
  Keys.onEnterPressed: event => { if (!event.isAutoRepeat) triggered(); }
  Keys.onSpacePressed: event => { if (!event.isAutoRepeat) triggered(); }
  Accessible.name: title
  Controls.ToolTip.visible: hovered && title.length > 0
  Controls.ToolTip.text: title
  Controls.ToolTip.delay: 600

  Item {
    id: face
    anchors.fill: parent
    scale: area.pressed ? 0.97 : (root.hovered ? 1.03 : 1)
    transformOrigin: Item.Center
    opacity: root.scatter ? 0 : 1
    y: root.scatter ? 40 : 0
    rotation: root.scatter ? 8 : 0
    Behavior on opacity { NumberAnimation { duration: 380 } }
    Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.InBack } }
    Behavior on rotation { NumberAnimation { duration: 420; easing.type: Easing.InBack } }
    Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

    SequentialAnimation on scale {
      running: root.armed; loops: Animation.Infinite
      NumberAnimation { to: 1.05; duration: 420; easing.type: Easing.InOutSine }
      NumberAnimation { to: 1.0; duration: 420; easing.type: Easing.InOutSine }
      onRunningChanged: if (!running) face.scale = 1
    }

    Rectangle {
      antialiasing: true
      x: root.hovered ? 9 : 6; y: x
      width: parent.width; height: parent.height
      color: root.colors.shadow
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]
      bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
      Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
    }

    Rectangle {
      id: body
      antialiasing: true
      anchors.fill: parent
      color: root.hovered ? Qt.lighter(root.colors.bg, 1.2) : root.colors.bg
      topLeftRadius: root.radii[0]; topRightRadius: root.radii[1]
      bottomRightRadius: root.radii[2]; bottomLeftRadius: root.radii[3]
      Behavior on color { ColorAnimation { duration: Theme.motionBase } }

      border.width: root.activeFocus ? 3 : 0
      border.color: Theme.primary

      // Oversized glyph bleeding off the corner: the maximalist backdrop.
      Text {
        anchors { right: parent.right; rightMargin: -6; bottom: parent.bottom; bottomMargin: -10 }
        text: root.icon
        font.family: root.iconFont; font.pixelSize: root.small ? 70 : 110
        color: root.colors.fg; opacity: 0.12
        rotation: root.hovered ? -10 : 0
        Behavior on rotation { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }
      }

      Text {
        x: 16; y: root.small ? 10 : 14
        text: root.armed ? "" : root.icon
        font.family: Theme.iconFont; font.pixelSize: root.small ? 26 : 38
        color: root.colors.fg
      }

      Text {
        anchors { left: parent.left; leftMargin: 16; bottom: parent.bottom; bottomMargin: root.small ? 10 : 14 }
        width: parent.width - 20
        text: (root.armed ? "Confirm" : root.title).toUpperCase()
        elide: Text.ElideRight
        color: root.colors.fg
        font { family: Theme.fontDisplay; pixelSize: root.small ? 14 : 18; weight: 800; letterSpacing: 0.2 }
      }
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
