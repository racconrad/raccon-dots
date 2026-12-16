import QtQuick
import Quickshell

// Shared by the menu's Config page and the workshop's Desktop card.
Column {
  id: root
  spacing: 6

  property bool barRow: true
  signal opening

  readonly property bool ascii: Theme.liveScene === "ascii"

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }
  function openScreen(name) {
    root.opening();
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "extras", "open", name]);
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "close", "menu"]);
  }

  ConfigRow {
    visible: root.barRow
    width: root.width; label: "Bar position"; icon: root.glyph(0xf0614); stacked: true; clickable: false
    ConfigEdgePicker {
      width: parent.width; height: 96
      current: Theme.barPosition; gap: Prefs.barGap; level: Prefs.barOpacity
      onPicked: edge => Theme.setting("bar_position", edge)
    }
  }
  ConfigRow {
    width: root.width; label: "Music indicator"; icon: root.glyph(0xf075a); on: Theme.musicShown
    state_: Theme.musicShown ? "Shown in the bar" : "Hidden from the bar"
    onTriggered: Theme.setting("music_shown", !Theme.musicShown)
    ConfigSwitch { on: Theme.musicShown }
  }
  ConfigRow {
    width: root.width; label: "Music stage"; icon: root.glyph(0xf04c3)
    state_: "Full-screen visualizer"
    onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-stage"])
    Rectangle {
      width: pill.implicitWidth + 20; height: 26; radius: 13; antialiasing: true
      color: Theme.secondary_container
      Text {
        id: pill
        anchors.centerIn: parent; text: "Toggle"; color: Theme.on_secondary_container
        font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.Bold }
      }
    }
  }
  ConfigRow {
    width: root.width; label: "ASCII wallpaper"; icon: root.glyph(0xf0e09); on: root.ascii
    state_: root.ascii ? "Animated, follows the audio" : "Off"
    onTriggered: Theme.setting("live_background", root.ascii ? "" : "ascii")
    ConfigSwitch { on: root.ascii }
  }
  ConfigRow {
    width: root.width; label: "Canvas dots"; icon: root.glyph(0xf01d8); on: Theme.canvasDots
    state_: Theme.canvasDots ? "Dots follow the camera" : "Off"
    onTriggered: Theme.setting("canvas_dots", !Theme.canvasDots)
    ConfigSwitch { on: Theme.canvasDots }
  }
  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Do not disturb"; icon: root.glyph(0xf009b); on: Notify.dnd
    state_: Notify.dnd ? "Only critical popups" : "Popups on"
    onTriggered: Notify.toggleDnd()
    ConfigSwitch { on: Notify.dnd }
  }
  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Popup duration"; icon: root.glyph(0xf051b); clickable: false
    ConfigChoice {
      options: [1, 3, 5, 8].map(seconds => ({ label: seconds + " s", value: seconds }))
      current: Notify.popupSeconds
      onPicked: value => Theme.setting("popup_seconds", value)
    }
  }
}
