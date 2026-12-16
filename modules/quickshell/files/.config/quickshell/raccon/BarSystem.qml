import QtQuick
import Quickshell
import Quickshell.Io

Grid {
  id: root
  property string iconFont: "Eva-Icons"
  columns: Theme.barVertical ? 1 : 32
  spacing: 5
  horizontalItemAlignment: Grid.AlignHCenter

  property int updateCount: 0

  Process {
    id: updateProc
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-update", "count"]
    stdout: SplitParser {
      onRead: line => {
        try {
          const v = JSON.parse(line);
          root.updateCount = parseInt((v && v.count !== undefined) ? v.count : v) || 0;
        } catch (e) {
          root.updateCount = parseInt(line.trim()) || 0;
        }
      }
    }
  }
  Timer { interval: 7200000; running: true; repeat: true; onTriggered: updateProc.running = true }
  Component.onCompleted: updateProc.running = true

  // Without a sized first child this piece was left unpainted after a cold start (Quickshell built against an older Qt). shortcut: drop once the package is rebuilt.
  Item { width: 1; height: 1 }

  readonly property var paperColors: Theme.tone("paper")

  Paper {
    width: root.updateCount > 0 ? (Theme.barVertical ? 40 : 46) : 0
    height: 30
    implicitWidth: width
    implicitHeight: height
    visible: root.updateCount > 0
    tip: root.updateCount + (root.updateCount === 1 ? " update available" : " updates available") + "\nClick to install"
    fill: root.paperColors.bg
    ink: Theme.ink
    shadowColor: "transparent"
    border: Theme.border
    shadowOffset: 4
    radius: height / 2
    bare: true
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: "\ueab0 " + root.updateCount
      font.family: root.iconFont
      font.pixelSize: 14
      color: root.paperColors.fg
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-open", "terminal", "-e", Quickshell.env("HOME") + "/.local/bin/raccon-update", "run"])
    }
  }

  BarBattery { iconFont: root.iconFont }
}
