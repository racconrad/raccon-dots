import QtQuick
import Quickshell
import Quickshell.Io

// Only on touch screens: on-screen keyboard and rotation. Hold the arrow to lock auto-rotation.
Paper {
  id: root

  property bool touch: false
  property bool locked: false
  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"
  readonly property var paperColors: Theme.tone("paper")

  Process {
    id: statusProc
    running: true
    command: [root.bin + "raccon-rotate", "status"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const s = JSON.parse(String(text));
          root.touch = !!s.touch;
          root.locked = !!s.locked;
        } catch (_) {}
      }
    }
  }

  Timer { id: refresh; interval: 400; onTriggered: statusProc.running = true }

  visible: touch
  width: visible ? content.width + 12 : 0
  height: 30
  implicitWidth: width
  implicitHeight: height
  fill: paperColors.bg
  ink: Theme.ink
  shadowColor: Theme.shadowColor
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  bare: true
  tilt: 0

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 4

    CutButton {
      width: 32; height: 28
      icon: "󰌌"
      Accessible.name: "On-screen keyboard"
      onClicked: Quickshell.execDetached([root.bin + "raccon-osk", "toggle"])
    }

    CutButton {
      width: 32; height: 28
      icon: root.locked ? "󰌾" : "󰑵"
      Accessible.name: root.locked ? "Rotate screen, auto-rotation locked" : "Rotate screen"
      holdable: true
      onClicked: Quickshell.execDetached([root.bin + "raccon-rotate", "next"])
      onHeld: { Quickshell.execDetached([root.bin + "raccon-rotate", "lock"]); refresh.restart(); }
    }
  }
}
