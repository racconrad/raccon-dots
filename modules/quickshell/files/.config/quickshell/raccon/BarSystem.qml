import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Grid {
  id: root
  property string iconFont: "Eva-Icons"
  property bool batteryOnly: false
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

  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  Paper {
    width: root.updateCount > 0 ? (Theme.barVertical ? 40 : 46) : 0
    height: 30
    implicitWidth: width
    implicitHeight: height
    visible: root.updateCount > 0
    fill: root.paperColors.bg
    ink: Theme.ink
    shadowColor: Theme.secondary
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

  IdleInhibitor {
    id: inhibitor
    enabled: false
  }

  Paper {
    visible: !root.batteryOnly
    width: 30
    height: 30
    implicitWidth: width
    implicitHeight: height
    fill: inhibitor.enabled ? root.primaryColors.bg : root.paperColors.bg
    ink: Theme.ink
    shadowColor: inhibitor.enabled ? Theme.primary : Theme.shadowColor
    border: Theme.border
    shadowOffset: 4
    radius: height / 2
    bare: !inhibitor.enabled
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: inhibitor.enabled ? "\ueac4" : "\ueb33"
      font.family: root.iconFont
      font.pixelSize: 15
      color: inhibitor.enabled ? root.primaryColors.fg : root.paperColors.fg
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: inhibitor.enabled = !inhibitor.enabled
    }
  }

  Paper {
    visible: !root.batteryOnly
    width: 30
    height: 30
    implicitWidth: width
    implicitHeight: height
    fill: root.paperColors.bg
    ink: Theme.ink
    shadowColor: Theme.shadowColor
    border: Theme.border
    shadowOffset: 4
    radius: height / 2
    bare: true
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: "\uebb6"
      font.family: root.iconFont
      font.pixelSize: 15
      color: root.paperColors.fg
    }
    WheelHandler {
      onWheel: (event) => {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-osd", "brightness", event.angleDelta.y > 0 ? "up" : "down"]);
      }
    }
  }
}
