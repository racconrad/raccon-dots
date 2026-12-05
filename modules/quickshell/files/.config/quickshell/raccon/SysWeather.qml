import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Opt-in weather: nothing leaves the machine until a city is saved.
Column {
  id: root
  readonly property string city: typeof Theme.settings.weather_city === "string" ? Theme.settings.weather_city : ""
  property var report: null
  spacing: 8

  function refresh() {
    root.report = null;
    if (root.city && !fetch.running) fetch.running = true;
  }
  onCityChanged: refresh()
  Component.onCompleted: refresh()

  Process {
    id: fetch
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-weather", root.city]
    stdout: StdioCollector { onStreamFinished: { try { root.report = JSON.parse(text); } catch (e) {} } }
  }

  Text {
    width: parent.width; wrapMode: Text.Wrap
    text: !root.city ? "Weather is off. Saving a city sends its name to open-meteo.com."
      : !root.report ? "Loading weather…"
      : root.report.error ? root.report.error
      : root.report.city + ": " + root.report.temperature + " °C, " + root.report.sky + ", wind " + root.report.wind + " km/h"
    color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14 }
  }

  RowLayout {
    width: parent.width
    spacing: 8
    Rectangle {
      Layout.fillWidth: true; Layout.preferredHeight: 32
      radius: 16; color: Theme.surface_container_highest
      border.width: input.activeFocus ? 2 : 0; border.color: Theme.primary
      TextInput {
        id: input
        anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
        verticalAlignment: TextInput.AlignVCenter; clip: true; activeFocusOnTab: true
        color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14 }
        Accessible.name: "Weather city"
        onAccepted: { Theme.setting("weather_city", text.trim()); text = ""; }
        Text { visible: !input.text && !input.activeFocus; anchors.verticalCenter: parent.verticalCenter; text: "City"; color: Theme.on_surface_variant; font: input.font }
      }
    }
    CutButton { text: "Save"; enabled: input.text.trim().length > 0; onClicked: input.accepted() }
    CutButton { text: "Off"; enabled: root.city.length > 0; onClicked: Theme.setting("weather_city", "") }
  }
}
