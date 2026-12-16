import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Item {
  id: root
  property string iconFont: "Eva-Icons"
  // The floating music card replaces this pill while it is open.
  property bool cardOpen: false

  readonly property var player: {
    const all = (Mpris.players && Mpris.players.values) ? Mpris.players.values : [];
    const p = all.find(item => item && item.isPlaying);
    return p ? p : (all.length > 0 ? all[0] : null);
  }
  readonly property bool isPlaying: Boolean(player && player.isPlaying)
  readonly property var colors: Theme.tone("tertiary")

  readonly property bool shown: !cardOpen && Theme.musicShown
  visible: shown
  // The transport controls only fit along a horizontal edge; a side bar keeps the round button.
  readonly property bool expanded: isPlaying && !Theme.barVertical
  implicitWidth: expanded ? content.implicitWidth + 16 : 30
  implicitHeight: 30
  width: shown ? implicitWidth : 0
  height: implicitHeight
  Behavior on implicitWidth { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }

  Paper {
    id: musicPaper
    width: root.width
    height: root.height
    implicitWidth: width
    implicitHeight: height
    fill: root.colors.bg
    ink: Theme.ink
    shadowColor: "transparent"
    border: Theme.border
    shadowOffset: 4
    radius: height / 2
    bare: true
    tilt: isPlaying ? 0.8 : -1.2

    Halftone {
      anchors.fill: parent
      color: Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, 0.08)
      visible: root.isPlaying
    }


    Row {
      id: content
      x: 8
      anchors.verticalCenter: parent.verticalCenter
      spacing: 6
      visible: root.expanded

      Spectrum {
        active: root.expanded
        anchors.verticalCenter: parent.verticalCenter
        height: 18
      }

      Text {
        text: "\ueba3"
        font.family: root.iconFont
        font.pixelSize: 16
        color: root.colors.fg
        anchors.verticalCenter: parent.verticalCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.player) root.player.previous() }
      }

      Text {
        text: root.isPlaying ? "\ueb4b" : "\ueb68"
        font.family: root.iconFont
        font.pixelSize: 16
        color: root.colors.fg
        anchors.verticalCenter: parent.verticalCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.player) root.player.togglePlaying() }
      }

      Text {
        text: "\ueba5"
        font.family: root.iconFont
        font.pixelSize: 16
        color: root.colors.fg
        anchors.verticalCenter: parent.verticalCenter
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: if (root.player) root.player.next() }
      }
    }

    Text {
      anchors.centerIn: parent
      visible: !root.expanded
      text: root.isPlaying ? "󰝚" : "\ueb68"
      font.family: root.isPlaying ? Theme.fontMono : root.iconFont
      font.pixelSize: 16
      color: root.colors.fg
    }

    MouseArea {
      anchors.fill: parent
      z: -1
      acceptedButtons: Qt.LeftButton | Qt.RightButton
      cursorShape: Qt.PointingHandCursor
      onClicked: (mouse) => {
        if (mouse.button === Qt.RightButton)
          Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-player"]);
        else
          Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "open", "music"]);
      }
    }

    WheelHandler {
      onWheel: (event) => Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-osd", "volume", event.angleDelta.y > 0 ? "up" : "down"])
    }
  }
}
