import QtQuick
import QtQuick.Controls as Controls

// Flat action tile in the bar style: neutral at rest, the tone colour appears on hover, selection and arming.
Item {
  id: root

  property string icon: ""
  property string title: ""
  property string tone: "primary"
  property bool danger: false
  property bool armed: false
  property bool iconOnly: false
  // Full-width row: icon and label side by side, left aligned, for vertical lists.
  property bool horizontal: false
  property bool selected: false
  // Kept so existing callers still compile; the flat style has a single silhouette.
  property int shape: 0
  property string iconFont: Theme.fontMono
  signal triggered

  readonly property bool hovered: area.containsMouse
  readonly property bool lit: hovered || selected || armed || activeFocus

  activeFocusOnTab: true
  Keys.onReturnPressed: event => { if (!event.isAutoRepeat) triggered(); }
  Keys.onEnterPressed: event => { if (!event.isAutoRepeat) triggered(); }
  Keys.onSpacePressed: event => { if (!event.isAutoRepeat) triggered(); }
  Accessible.name: title
  Controls.ToolTip.visible: hovered && title.length > 0
  Controls.ToolTip.text: title
  Controls.ToolTip.delay: 400
  readonly property var colors: Theme.tone(armed && danger ? "error" : tone)

  Rectangle {
    id: body
    antialiasing: true
    anchors.fill: parent
    radius: root.iconOnly ? height / 2 : 14
    color: root.lit ? root.colors.bg : Theme.surface_container_highest
    scale: area.pressed ? 0.97 : (root.hovered ? 1.03 : 1)
    Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
    Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

    Rectangle {
      anchors.fill: parent; color: "transparent"; antialiasing: true
      radius: parent.radius
      visible: root.activeFocus
      border.width: 2; border.color: Theme.primary
    }

    Grid {
      x: root.horizontal ? 18 : (parent.width - width) / 2
      anchors.verticalCenter: parent.verticalCenter
      columns: root.horizontal ? 2 : 1
      spacing: root.horizontal ? 14 : 8
      horizontalItemAlignment: Grid.AlignHCenter
      verticalItemAlignment: Grid.AlignVCenter
      // Accent chip behind the icon keeps every tile coloured at rest.
      Rectangle {
        antialiasing: true
        width: root.iconOnly ? 0 : (root.horizontal ? 34 : 44); height: width; radius: width / 2
        visible: !root.iconOnly
        color: root.lit ? Qt.alpha(root.colors.fg, 0.2) : root.colors.bg
        Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
        Text {
          anchors.centerIn: parent
          text: root.armed ? "\uea61" : root.icon
          color: root.colors.fg
          font.family: root.armed ? Theme.iconFont : root.iconFont
          font.pixelSize: root.horizontal ? 20 : 24
          rotation: root.hovered ? 6 : 0
          Behavior on rotation { enabled: Theme.animations; NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }
        }
      }
      Text {
        visible: root.iconOnly
        text: root.armed ? "\uea61" : root.icon
        color: root.lit ? root.colors.fg : Theme.on_surface
        font.family: root.armed ? Theme.iconFont : root.iconFont
        font.pixelSize: 18
      }
      Text {
        visible: !root.iconOnly
        text: root.horizontal ? (root.armed ? "Confirm " + root.title : root.title) : (root.armed ? "Confirm" : root.title)
        color: root.lit ? root.colors.fg : Theme.on_surface
        font { family: Theme.fontDisplay; pixelSize: root.horizontal ? 15 : 13; weight: Font.DemiBold }
      }
    }

    Text {
      visible: root.horizontal && root.selected
      anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
      text: "\uea61"
      color: root.colors.fg
      font.family: Theme.iconFont; font.pixelSize: 20
    }
  }

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
