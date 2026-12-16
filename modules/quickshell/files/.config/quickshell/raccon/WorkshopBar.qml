import QtQuick

// Where the bar sits, what it shows and in which order.
Column {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2

  WorkshopBarPreview { width: parent.width }

  Row {
    width: parent.width
    spacing: 14

    Column {
      width: root.half
      spacing: 14

      WorkshopCard {
        width: parent.width; title: "PLACE"
        WorkshopChoice {
          width: parent.width; label: "Shape"
          options: [{ value: "classic", text: "Classic" }, { value: "island", text: "Island" }, { value: "off", text: "No bar" }]
          value: Prefs.barStyle
          onPicked: style => Theme.setting("bar_style", style)
        }
        ConfigEdgePicker {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 190; height: 112
          current: Theme.barPosition; gap: Prefs.barGap; level: Prefs.barOpacity
          onPicked: edge => Theme.setting("bar_position", edge)
        }
        WorkshopSlider { width: parent.width; label: "Distance from the edge"; from: 0; to: 24; suffix: " px"; value: Prefs.barGap; onMoved: v => Theme.setting("bar_gap", v) }
        WorkshopSlider { width: parent.width; label: "Backdrop opacity"; from: 30; to: 100; step: 5; suffix: "%"; value: Math.round(Prefs.barOpacity * 100); onMoved: v => Theme.setting("bar_opacity", v) }
      }

      WorkshopCard {
        width: parent.width; title: "WORKSPACES"; tone: "secondary"
        WorkshopChoice {
          width: parent.width; label: "How many to list"
          options: [0, 3, 5, 7, 9].map(n => ({ value: n, text: n ? String(n) : "Auto" }))
          value: Prefs.barWorkspaces
          onPicked: n => Theme.setting("bar_workspaces", n)
        }
        WorkshopSwitch { width: parent.width; label: "Open windows in the middle"; checked: Prefs.barApps; onToggled: on => Theme.setting("bar_apps", on) }
      }

      WorkshopCard {
        width: parent.width; title: "CLOCK"; tone: "tertiary"
        WorkshopSwitch { width: parent.width; label: "12-hour time"; checked: Prefs.clock12h; onToggled: on => Theme.setting("clock_12h", on) }
        WorkshopSwitch { width: parent.width; label: "Seconds"; checked: Prefs.clockSeconds; onToggled: on => Theme.setting("clock_seconds", on) }
        WorkshopSwitch { width: parent.width; label: "Date sticker"; checked: Prefs.clockDate; onToggled: on => Theme.setting("clock_date", on) }
      }
    }

    Column {
    width: root.half
    spacing: 14

    WorkshopCard {
      width: parent.width; title: "PIECES"
      WorkshopPieces { width: parent.width }
      Row {
        spacing: 10
        CutButton { text: "Reset pieces"; tone: "tertiary"; onClicked: BarPieces.reset() }
        Text { anchors.verticalCenter: parent.verticalCenter; text: "Drag, or Shift+arrows"; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
      }
    }

    WorkshopCard {
      width: parent.width; title: "DETAILS"; tone: "secondary"
      Repeater {
        model: BarPieces.details
        WorkshopSwitch {
          required property var modelData
          width: parent.width; label: modelData.label
          checked: Prefs.option(modelData.key)
          onToggled: on => Theme.setting(modelData.key, on)
        }
      }
    }
    }
  }
}
