import QtQuick

// Everyday helpers. All of them stay quiet until switched on or called.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "FOCUS"
      WorkshopSlider { width: parent.width; label: "Session length"; from: 5; to: 120; step: 5; suffix: " min"; value: Prefs.focusMinutes; onMoved: v => Theme.setting("focus_minutes", v) }
      CutButton { text: Focus.active ? "End focus" : "Start focus"; tone: "primary"; onClicked: Focus.toggle() }
      Text { width: parent.width; wrapMode: Text.Wrap; text: "Super+Alt+D: quiet popups, no bar and a countdown."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
    }
    WorkshopCard {
      width: parent.width; title: "WARNINGS"; tone: "tertiary"
      WorkshopSwitch { width: parent.width; label: "Low battery (20% and 10%)"; checked: Prefs.alertBattery; onToggled: on => Theme.setting("alert_battery", on) }
      WorkshopSwitch { width: parent.width; label: "System disk over 90%"; checked: Prefs.alertDisk; onToggled: on => Theme.setting("alert_disk", on) }
    }
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "SEARCH"; tone: "secondary"
      WorkshopSwitch { width: parent.width; label: "Calculator and units"; checked: Prefs.calculator; onToggled: on => Theme.setting("calculator", on) }
      Text { width: parent.width; wrapMode: Text.Wrap; text: "Type 12*(3+4) or 10 km to mi in the menu."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
    }
    WorkshopCard {
      width: parent.width; title: "QUICK NOTE"
      NoteFolder { width: parent.width }
      Text { width: parent.width; wrapMode: Text.Wrap; text: "Super+Alt+J appends to a file named after the day."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
    }
  }
}
