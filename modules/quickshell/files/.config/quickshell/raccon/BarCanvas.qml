import QtQuick

// Canvas state of the focused workspace, shown for a moment when it changes; a click switches it.
Paper {
  id: root

  property string iconFont: "Eva-Icons"
  readonly property bool on: CanvasState.on
  readonly property var tone: on ? Theme.tone("primary") : Theme.tone("paper")

  // Folded to nothing at rest; Super+Shift+T and Config switch the canvas without it.
  property bool peek: false
  property real size: peek ? 30 : 0
  Behavior on size { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }
  function flash() { peek = true; fold.restart(); }
  onOnChanged: flash()
  Connections { target: CanvasState; function onWorkspaceChanged() { root.flash(); } }
  HoverHandler { id: over }
  Timer { id: fold; interval: 3000; onTriggered: if (over.hovered) restart(); else root.peek = false }

  width: Theme.barVertical ? 34 : size
  height: Theme.barVertical ? size : 30
  opacity: size / 30
  implicitWidth: width
  implicitHeight: height
  fill: tone.bg
  ink: Theme.ink
  shadowColor: "transparent"
  border: 0
  radius: 15
  bare: !on
  tilt: 0
  tip: (on ? "Canvas on" : "Canvas off, windows tile") + " · workspace " + CanvasState.workspace + "\nClick to turn it " + (on ? "off" : "on")

  Text {
    anchors.centerIn: parent
    text: String.fromCodePoint(root.on ? 0xf06e4 : 0xf056e)
    font.family: Theme.fontMono
    font.pixelSize: 17
    color: root.tone.fg
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: CanvasState.toggle()
  }
}
