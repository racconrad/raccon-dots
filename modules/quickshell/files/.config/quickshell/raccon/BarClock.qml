import QtQuick
import Quickshell

Grid {
  id: root
  property string iconFont: "Eva-Icons"
  property bool narrow: false
  columns: Theme.barVertical ? 1 : 32
  spacing: 5
  horizontalItemAlignment: Grid.AlignHCenter

  property string timeString: ""
  property string dateString: ""
  property string longDate: ""

  readonly property var clockColors: Theme.tone("primary")
  readonly property var paperColors: Theme.tone("paper")
  readonly property var errColors: Theme.tone("error")

  function updateTime() {
    const d = ticker.date;
    const seconds = Prefs.clockSeconds ? ":ss" : "";
    const custom = Prefs.clockFormat;
    const text = Qt.formatDateTime(d, custom || (Prefs.clock12h ? "h:mm" + seconds + " AP" : "hh:mm" + seconds));
    // A side bar has no room for AM or PM beside the digits.
    root.timeString = Theme.barVertical && !custom ? text.split(" ")[0] : text;
    root.dateString = Qt.formatDate(d, Prefs.dateFormat);
    root.longDate = Qt.formatDate(d, "dddd, d MMMM yyyy");
  }

  SystemClock {
    id: ticker
    precision: (Prefs.clockFormat ? Prefs.clockFormat.includes("s") : Prefs.clockSeconds) ? SystemClock.Seconds : SystemClock.Minutes
    onDateChanged: root.updateTime()
  }
  // The time format depends on settings that can change between ticks.
  readonly property string format: [Prefs.clock12h, Prefs.clockSeconds, Prefs.clockFormat, Prefs.dateFormat, Theme.barVertical].join()
  onFormatChanged: updateTime()
  Component.onCompleted: updateTime()

  Paper {
    tip: "Display options"
    visible: Prefs.option("clock_display_button")
    width: Prefs.option("clock_display_button") ? 28 : 0
    height: 30
    implicitWidth: width
    implicitHeight: height
    fill: root.paperColors.bg
    ink: Theme.ink
    shadowColor: "transparent"
    border: 0
    shadowOffset: 4
    radius: height / 2
    bare: true
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: "\ueb31"
      font.family: root.iconFont
      font.pixelSize: 15
      color: root.paperColors.fg
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "toggle", "display"])
    }
  }

  Paper {
    id: clockPaper
    tip: root.longDate + "\nClick for the calendar"
    width: Theme.barVertical ? 34 : clockRow.width + 20
    height: Theme.barVertical ? clockRow.height + 14 : 30
    implicitWidth: width
    implicitHeight: height
    fill: root.clockColors.bg
    ink: Theme.ink
    shadowColor: "transparent"
    border: 0
    shadowOffset: 4
    radius: Math.min(width, height) / 2
    bare: true
    tilt: 0
    Row {
      id: clockRow
      anchors.centerIn: parent
      spacing: 8

      Text {
        text: Theme.barVertical ? root.timeString.replace(/:/g, "\n") : root.timeString
        horizontalAlignment: Text.AlignHCenter
        lineHeight: 0.9
        font.family: Theme.fontDisplay
        font.pixelSize: 15
        font.weight: 800
        color: root.clockColors.fg
        anchors.verticalCenter: parent.verticalCenter
      }

      Sticker {
        visible: Prefs.clockDate && !root.narrow && !Theme.barVertical
        text: root.dateString
        tone: "primary"
        tilt: 2.0
        anchors.verticalCenter: parent.verticalCenter
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/desktop-panel", "calendar"])
    }
  }

  Paper {
    tip: "Session\nLock, sleep, log out or power off"
    visible: Prefs.option("clock_power_button")
    width: Prefs.option("clock_power_button") ? 30 : 0
    height: 30
    implicitWidth: width
    implicitHeight: height
    fill: root.errColors.bg
    ink: Theme.ink
    shadowColor: "transparent"
    border: 0
    shadowOffset: 4
    radius: height / 2
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: "\ueb70"
      font.family: root.iconFont
      font.pixelSize: 16
      color: root.errColors.fg
    }
    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-float", "session"])
    }
  }
}
