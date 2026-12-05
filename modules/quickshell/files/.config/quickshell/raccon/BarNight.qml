import QtQuick
import Quickshell
import Quickshell.Io

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  property bool on: false
  property bool auto: false
  property int temp: 4000

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/raccon-nightlight"
  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  function run(arg) {
    Quickshell.execDetached([root.bin, arg]);
    refreshTimer.restart();
  }

  Process {
    id: statusProc
    command: [root.bin, "status"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const s = JSON.parse(String(text));
          root.on = !!s.on;
          root.auto = !!s.auto;
          root.temp = s.temp | 0;
        } catch (_) {}
      }
    }
  }

  // Lets the script finish before status is read back.
  Timer {
    id: refreshTimer
    interval: 400
    onTriggered: if (!statusProc.running) statusProc.running = true
  }

  Timer {
    interval: 600000
    running: root.auto
    repeat: true
    onTriggered: root.run("auto")
  }

  Component.onCompleted: refreshTimer.restart()

  HoverHandler { id: hh }

  // Collapsed to the moon; the temperature and mode open on hover.
  height: 30
  width: content.width + 16
  Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  implicitWidth: width
  implicitHeight: height
  fill: root.on ? root.primaryColors.bg : root.paperColors.bg
  ink: Theme.ink
  shadowColor: root.on ? Theme.primary : Theme.shadowColor
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  bare: !root.on
  tilt: 0

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 5

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.on ? "" : ""
      font.family: root.iconFont
      font.pixelSize: 15
      color: root.on ? root.primaryColors.fg : root.paperColors.fg
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      visible: hh.hovered && !Theme.barVertical
      text: root.temp + "K" + (root.auto ? " auto" : "")
      font.family: Theme.fontMono
      font.pixelSize: 11
      color: root.on ? root.primaryColors.fg : root.paperColors.fg
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => root.run(mouse.button === Qt.RightButton ? "auto" : "toggle")
    onWheel: wheel => root.run(wheel.angleDelta.y > 0 ? "cooler" : "warmer")
  }
}
