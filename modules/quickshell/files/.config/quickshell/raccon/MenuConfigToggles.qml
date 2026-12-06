import QtQuick
import Quickshell

Column {
  id: root
  spacing: 6

  property bool barRow: true
  signal opening

  readonly property bool ascii: Theme.settings.ascii_wallpaper === true
  readonly property var durations: [1, 3, 5, 8]
  readonly property var edges: ["bottom", "left", "top", "right"]

  function openScreen(name) {
    root.opening();
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "extras", "open", name]);
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "close", "menu"]);
  }

  ConfigRow {
    visible: root.barRow
    width: root.width; label: "Bar position"; icon: "󰘔"
    state_: Theme.barPosition.charAt(0).toUpperCase() + Theme.barPosition.slice(1) + " edge"
    onTriggered: Theme.setting("bar_position", root.edges[(root.edges.indexOf(Theme.barPosition) + 1) % root.edges.length])
  }
  ConfigRow {
    width: root.width; label: "Music indicator"; icon: "󰝚"; on: Theme.musicShown
    state_: Theme.musicShown ? "Shown in the bar" : "Hidden from the bar"
    onTriggered: Theme.setting("music_shown", !Theme.musicShown)
  }
  ConfigRow {
    width: root.width; label: "Music stage"; icon: "󰓃"
    state_: "Full-screen visualizer on or off"
    onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-stage"])
  }
  ConfigRow {
    width: root.width; label: "ASCII wallpaper"; icon: "󰸉"; on: root.ascii
    state_: root.ascii ? "Animated, follows the audio" : "Off"
    onTriggered: Theme.setting("ascii_wallpaper", !root.ascii)
  }
  ConfigRow {
    width: root.width; label: "Canvas dots"; icon: "󰇘"; on: Theme.canvasDots
    state_: Theme.canvasDots ? "Dots follow the camera" : "Off"
    onTriggered: Theme.setting("canvas_dots", !Theme.canvasDots)
  }
  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Do not disturb"; icon: "󰂛"; on: Notify.dnd
    state_: Notify.dnd ? "Only critical popups" : "Popups on"
    onTriggered: Notify.toggleDnd()
  }
  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Popup duration"; icon: "󰔛"
    state_: Notify.popupSeconds + " s"
    onTriggered: Theme.setting("popup_seconds", root.durations[(root.durations.indexOf(Notify.popupSeconds) + 1) % root.durations.length])
  }

  Row {
    spacing: 8
    CutButton { text: "About"; tone: "primary"; onClicked: root.openScreen("about") }
    CutButton { text: "System"; tone: "secondary"; onClicked: root.openScreen("system") }
    CutButton { text: "Lyrics"; tone: "tertiary"; onClicked: root.openScreen("lyrics") }
  }
}
