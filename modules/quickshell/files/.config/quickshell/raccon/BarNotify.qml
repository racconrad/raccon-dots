import QtQuick
import Quickshell
import Quickshell.Io

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  property int count: 0
  property bool dnd: false
  property bool hasNotifications: count > 0

  readonly property var tertiaryColors: Theme.tone("tertiary")
  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  implicitHeight: 30
  implicitWidth: contentRow.width + 16
  height: 30
  width: implicitWidth

  fill: dnd ? tertiaryColors.bg : paperColors.bg
  ink: Theme.ink
  shadowColor: dnd ? tertiaryColors.shadow : Theme.shadowColor
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  bare: !dnd
  tilt: 0

  Process {
    id: swayncProc
    command: ["swaync-client", "-swb"]
    running: true
    stdout: SplitParser {
      onRead: line => {
        const text = line.trim();
        if (!text) return;
        try {
          const data = JSON.parse(text);
          root.count = parseInt(data.text, 10) || 0;
          const alt = String(data.alt || "");
          root.dnd = alt.startsWith("dnd");
        } catch (_) {}
      }
    }
    onExited: (exitCode, exitStatus) => {
      restartTimer.restart();
    }
  }

  Timer {
    id: restartTimer
    interval: 3000
    repeat: false
    onTriggered: {
      if (!swayncProc.running) {
        swayncProc.running = true;
      }
    }
  }

  Row {
    id: contentRow
    anchors.centerIn: parent
    spacing: 5

    Text {
      id: bellIcon
      anchors.verticalCenter: parent.verticalCenter
      text: root.dnd ? "\uea45" : "\uea46"
      font.family: root.iconFont
      font.pixelSize: 15
      color: root.dnd ? root.tertiaryColors.fg : root.paperColors.fg
    }

    Rectangle {
      id: badge
      anchors.verticalCenter: parent.verticalCenter
      visible: root.hasNotifications
      width: Math.max(16, badgeText.implicitWidth + 8)
      height: 16
      radius: height / 2
      color: root.primaryColors.bg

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
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) {
        Quickshell.execDetached(["swaync-client", "-t", "-sw"]);
      } else if (mouse.button === Qt.RightButton) {
        Quickshell.execDetached(["swaync-client", "-d", "-sw"]);
      } else if (mouse.button === Qt.MiddleButton) {
        Quickshell.execDetached(["swaync-client", "-C", "-sw"]);
      }
    }
  }
}
