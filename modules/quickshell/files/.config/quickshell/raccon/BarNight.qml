import QtQuick

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  HoverHandler { id: hh }

  height: 30
  width: content.width + 10
  Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  implicitWidth: width
  implicitHeight: height
  fill: NightState.on ? root.primaryColors.bg : root.paperColors.bg
  ink: Theme.ink
  shadowColor: "transparent"
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  tip: (NightState.on ? "Night light on, " + NightState.temp + "K" + (NightState.auto ? " (auto)" : "") : "Night light off") + "\nClick to toggle · scroll for warmth · right-click for auto"
  bare: !NightState.on
  tilt: 0

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 5

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: NightState.on ? "" : ""
      font.family: root.iconFont
      font.pixelSize: 15
      color: NightState.on ? root.primaryColors.fg : root.paperColors.fg
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => NightState.run(mouse.button === Qt.RightButton ? "auto" : "toggle")
    onWheel: wheel => NightState.run(wheel.angleDelta.y > 0 ? "cooler" : "warmer")
  }
}
