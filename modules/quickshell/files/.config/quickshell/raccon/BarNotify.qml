import QtQuick

Paper {
  id: root
  property string iconFont: "Eva-Icons"
  visible: !Notify.external

  readonly property int count: Notify.count
  readonly property bool dnd: Notify.dnd
  readonly property bool hasNotifications: count > 0

  readonly property var tertiaryColors: Theme.tone("tertiary")
  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  implicitHeight: 30
  implicitWidth: 28
  height: 30
  width: Notify.external ? 0 : implicitWidth

  fill: dnd ? tertiaryColors.bg : paperColors.bg
  ink: Theme.ink
  shadowColor: "transparent"
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  tip: (root.dnd ? "Do not disturb is on" : (root.count > 0 ? root.count + (root.count === 1 ? " notification" : " notifications") : "No notifications")) + "\nClick to open"
  bare: !dnd
  tilt: 0

  // A new notification shakes the bell once.
  Connections {
    target: Notify
    function onArrived() { if (!Notify.dnd) wiggle.restart(); }
  }

  Text {
    id: bellIcon
    anchors.centerIn: parent
    text: root.dnd ? "\uea45" : "\uea46"
    font.family: root.iconFont
    font.pixelSize: 16
    color: root.dnd ? root.tertiaryColors.fg : root.paperColors.fg
    transformOrigin: Item.Top

    SequentialAnimation on rotation {
      id: wiggle
      running: false
      NumberAnimation { to: 16; duration: 70 }
      NumberAnimation { to: -16; duration: 110 }
      NumberAnimation { to: 10; duration: 90 }
      NumberAnimation { to: -6; duration: 80 }
      NumberAnimation { to: 0; duration: 70 }
    }
  }

  // The count sits on the bell's corner instead of widening the pill.
  Rectangle {
    id: badge
    visible: root.hasNotifications && !root.dnd
    x: parent.width - width + 5
    y: -5
    width: Math.max(16, badgeText.implicitWidth + 8)
    height: 16
    radius: height / 2
    color: root.primaryColors.bg
    border.width: 2
    border.color: root.paperColors.bg

    Text {
      id: badgeText
      anchors.centerIn: parent
      text: root.count > 99 ? "99+" : String(root.count)
      font.family: Theme.fontMono
      font.pixelSize: 10
      font.bold: true
      color: root.primaryColors.fg
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) Notify.toggleCenter();
      else if (mouse.button === Qt.RightButton) Notify.toggleDnd();
      else Notify.clear();
    }
  }
}
