import QtQuick
import Quickshell

WorkshopCard {
  id: root
  title: "CLOCK"
  tone: "tertiary"

  SystemClock { id: now; precision: SystemClock.Seconds }

  WorkshopSwitch { width: parent.width; label: "12-hour time"; checked: Prefs.clock12h; onToggled: on => Theme.setting("clock_12h", on) }
  WorkshopSwitch { width: parent.width; label: "Seconds"; checked: Prefs.clockSeconds; onToggled: on => Theme.setting("clock_seconds", on) }
  WorkshopSwitch { width: parent.width; label: "Date sticker"; checked: Prefs.clockDate; onToggled: on => Theme.setting("clock_date", on) }
  WorkshopChoice {
    width: parent.width; label: "Time format"
    options: [{ value: "", text: "Automatic" }, { value: "HH.mm", text: "14.05" }, { value: "h:mm ap", text: "2:05 pm" }, { value: "HH'h' mm", text: "14h 05" }]
    value: Prefs.clockFormat
    onPicked: format => Theme.setting("clock_format", format)
  }
  WorkshopField {
    width: parent.width; placeholder: "Own format: HH:mm:ss, h AP"
    text: Prefs.clockFormat
    onTextChanged: if (text !== Prefs.clockFormat) Theme.setting("clock_format", text)
  }
  WorkshopChoice {
    width: parent.width; label: "Date format"
    options: [{ value: "ddd d MMM", text: "Tue 5 Mar" }, { value: "dd/MM", text: "05/03" }, { value: "d MMMM", text: "5 March" }, { value: "yyyy-MM-dd", text: "2030-03-05" }]
    value: Prefs.dateFormat
    onPicked: format => Theme.setting("date_format", format)
  }
  WorkshopField {
    width: parent.width; placeholder: "Own format: dddd d, MMM yyyy"
    text: String(Theme.settings.date_format ?? "")
    onTextChanged: if (text !== String(Theme.settings.date_format ?? "")) Theme.setting("date_format", text)
  }
  Text {
    text: "Now: " + Qt.formatDateTime(now.date, Prefs.clockFormat || (Prefs.clock12h ? "h:mm AP" : "hh:mm")) + "  ·  " + Qt.formatDate(now.date, Prefs.dateFormat)
    color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
  }
}
