import QtQuick

Column {
  id: root
  spacing: 6

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }

  ConfigRow {
    width: root.width; label: "Position"; state_: "Screen edge the bar sits on"
    icon: root.glyph(0xf0614); stacked: true; clickable: false
    ConfigChoice {
      width: parent.width; stretch: true
      options: [{ value: "bottom", label: "Bottom" }, { value: "top", label: "Top" }, { value: "left", label: "Left" }, { value: "right", label: "Right" }]
      current: Theme.barPosition
      onPicked: edge => Theme.setting("bar_position", edge)
    }
  }
  ConfigRow {
    width: root.width; label: "Workspaces"; state_: "How many numbers are listed"
    icon: root.glyph(0xf0570); clickable: false
    ConfigChoice {
      options: [3, 5, 7, 9].map(n => ({ label: String(n), value: n }))
      current: Prefs.barWorkspaces || 5
      onPicked: value => Theme.setting("bar_workspaces", value)
    }
  }
  ConfigRow {
    width: root.width; label: "Open apps"; state_: "Click focuses a window, middle click closes it"
    icon: root.glyph(0xf003b); on: Prefs.barApps
    onTriggered: Theme.setting("bar_apps", !Prefs.barApps)
    ConfigSwitch { on: Prefs.barApps }
  }

  ConfigHeading { text: "Clock" }
  Repeater {
    model: [
      { key: "clock_12h", label: "12-hour clock", detail: "Show AM and PM instead of 24 hours", on: Prefs.clock12h },
      { key: "clock_date", label: "Date", detail: "Weekday and day beside the time", on: Prefs.clockDate },
      { key: "clock_seconds", label: "Seconds", detail: "Count seconds in the time", on: Prefs.clockSeconds }
    ]
    ConfigRow {
      id: option
      required property var modelData
      width: root.width; label: modelData.label; state_: modelData.detail
      icon: root.glyph(0xf0150); on: modelData.on
      onTriggered: Theme.setting(modelData.key, !modelData.on)
      ConfigSwitch { on: option.on }
    }
  }

  ConfigHeading { text: "Status pieces" }
  Repeater {
    model: BarPieces.defaults
    ConfigRow {
      id: piece
      required property string modelData
      width: root.width; label: BarPieces.catalog[modelData].label; state_: BarPieces.catalog[modelData].detail
      icon: BarPieces.glyph(modelData); on: BarPieces.shown(modelData)
      onTriggered: BarPieces.toggle(modelData)
      ConfigSwitch { on: piece.on }
    }
  }
}
