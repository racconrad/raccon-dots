import QtQuick

Column {
  id: root
  spacing: 6

  ConfigHeading {
    visible: Notify.external
    width: root.width; wrapMode: Text.WordWrap
    text: "Another notification daemon is running"
  }

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }

  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Do not disturb"; icon: root.glyph(0xf009b); on: Notify.dnd
    state_: "Only critical notifications pop up"
    onTriggered: Notify.toggleDnd()
    ConfigSwitch { on: Notify.dnd }
  }
  ConfigRow {
    visible: !Notify.external
    width: root.width; label: "Popup duration"; state_: "How long a popup stays on screen"; icon: root.glyph(0xf051b); clickable: false
    ConfigChoice {
      options: [1, 3, 5, 8].map(seconds => ({ label: seconds + " s", value: seconds }))
      current: Notify.popupSeconds
      onPicked: value => Theme.setting("popup_seconds", value)
    }
  }
}
