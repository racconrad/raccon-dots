import QtQuick

// The pill of one user widget: its icon, the last line its command printed, and its actions.
Paper {
  id: root

  required property string widgetId
  readonly property var def: UserWidgets.defs[widgetId] ?? ({})
  readonly property var output: UserWidgets.states[widgetId] ?? ({ text: "", tooltip: "" })
  readonly property string text: !UserWidgets.allowed ? "off" : def.error ? "!" : output.text
  readonly property string label: def.label || widgetId.slice(7)

  width: Theme.barVertical ? 34 : content.width + 16
  height: Theme.barVertical ? content.height + 14 : 30
  implicitWidth: width
  implicitHeight: height
  fill: Theme.tone("paper").bg
  shadowColor: "transparent"
  radius: Math.min(width, height) / 2
  bare: true
  tilt: 0
  tip: !UserWidgets.allowed ? label + "\nAllow your widgets in the Workshop"
    : def.error ? label + "\n" + def.error : (output.tooltip || def.tooltip || label)

  Grid {
    id: content
    anchors.centerIn: parent
    columns: Theme.barVertical ? 1 : 2
    spacing: 5
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter
    Text {
      visible: text !== ""
      text: root.def.icon ?? ""
      color: Theme.tone("paper").fg
      font { family: Theme.fontMono; pixelSize: 15 }
    }
    Text {
      visible: text !== ""
      width: Theme.barVertical ? 30 : implicitWidth
      horizontalAlignment: Text.AlignHCenter
      elide: Text.ElideRight
      text: root.text
      color: Theme.tone("paper").fg
      font { family: Theme.fontDisplay; pixelSize: 13; weight: 800 }
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => UserWidgets.run(mouse.button === Qt.RightButton ? root.def.rightClick
      : mouse.button === Qt.MiddleButton ? root.def.middleClick : root.def.click)
    onWheel: wheel => UserWidgets.run(wheel.angleDelta.y > 0 ? root.def.scrollUp : root.def.scrollDown)
  }
}
