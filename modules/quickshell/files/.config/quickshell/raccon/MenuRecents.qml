import QtQuick
import QtQuick.Layouts

// Recently launched apps as a strip of flat chips. The history is opt-in, so the strip also hosts the switch.
ColumnLayout {
  id: root

  property var catalogue: ({})
  readonly property bool enabled: catalogue.recent_enabled ?? false
  readonly property var items: catalogue.recent ?? []
  signal activated(var app)
  signal commandRequested(var args)

  spacing: 4

  RowLayout {
    Layout.fillWidth: true
    spacing: 8

    Text {
      text: "RECENT"
      color: Theme.on_surface_variant
      font { family: Theme.fontDisplay; pixelSize: 12; weight: 800; letterSpacing: 1 }
    }

    Text {
      Layout.fillWidth: true
      visible: !root.enabled || root.items.length === 0
      text: root.enabled ? "Launch an app and it shows up here." : "History is off."
      elide: Text.ElideRight
      color: Theme.on_surface_variant
      font.family: Theme.fontDisplay
      font.pixelSize: 12
    }

    Item { Layout.fillWidth: true; visible: root.enabled && root.items.length > 0 }

    MenuButton {
      text: root.enabled ? "Off" : "Turn on"
      hint: "Toggle recording launches"
      onClicked: root.commandRequested(["recent", root.enabled ? "disable" : "enable"])
    }

    MenuButton {
      visible: root.enabled
      glyph: "󰃢"
      hint: "Clear recent apps"
      onClicked: root.commandRequested(["recent", "clear"])
    }
  }

  RowLayout {
    visible: root.enabled && root.items.length > 0
    Layout.fillWidth: true
    spacing: 8

    Repeater {
      model: root.items

      Rectangle {
        id: chip
        required property var modelData
        required property int index
        Layout.fillWidth: true
        Layout.minimumHeight: 38
        Layout.preferredHeight: 38
        antialiasing: true
        radius: 19
        color: chipButton.hovered ? Theme.toneAt(index).bg : Theme.surface_container_highest
        scale: chipButton.down ? 0.97 : (chipButton.hovered ? 1.03 : 1)
        Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionBase } }
        Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 1.5 } }

        MenuButton {
          id: chipButton
          anchors.fill: parent
          anchors.leftMargin: 6; anchors.rightMargin: 6
          artwork: chip.modelData
          glyphSize: 26
          text: chip.modelData.name
          hint: chip.modelData.name
          fill: "transparent"
          ink: chipButton.hovered ? Theme.toneAt(chip.index).fg : Theme.on_surface
          onClicked: root.activated(chip.modelData)
        }
      }
    }
  }
}
