import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// One volume slider per application that is playing sound.
Column {
  id: root
  spacing: 6

  // shortcut: the menu sheet is capped in height, so only four apps fit; scroll the page if more are needed.
  readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream && n.audio
    && n.properties["media.class"] === "Stream/Output/Audio").slice(0, 4)
  PwObjectTracker { objects: Pipewire.nodes.values.filter(n => n.isStream) }

  visible: streams.length > 0
  Sticker { text: "Applications"; tone: "secondary" }

  Repeater {
    model: root.streams
    ColumnLayout {
      id: row
      required property var modelData
      readonly property var audio: modelData.audio
      readonly property real level: audio?.volume ?? 0
      width: root.width
      spacing: 2

      RowLayout {
        Layout.fillWidth: true
        Text {
          Layout.fillWidth: true
          text: row.modelData.properties["application.name"] || row.modelData.description || row.modelData.name
          textFormat: Text.PlainText; elide: Text.ElideRight
          color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.DemiBold }
        }
        Text { text: Math.round(row.level * 100) + "%"; color: Theme.on_surface_variant; font { family: Theme.fontMono; pixelSize: 11 } }
        CutButton {
          icon: row.audio?.muted ? "󰖁" : "󰕾"
          active: row.audio?.muted ?? false
          tone: "error"
          Accessible.name: "Mute application"
          onClicked: row.audio.muted = !row.audio.muted
        }
      }

      Rectangle {
        Layout.fillWidth: true; Layout.preferredHeight: 12
        radius: 6; color: Theme.surface_container_highest
        activeFocusOnTab: true
        border.width: activeFocus ? 2 : 0; border.color: Theme.primary
        function set(v) { if (row.audio) row.audio.volume = Math.max(0, Math.min(1, v)); }
        Keys.onLeftPressed: set(row.level - 0.05)
        Keys.onRightPressed: set(row.level + 0.05)
        Rectangle { width: parent.width * Math.min(1, row.level); height: parent.height; radius: 6; color: Theme.primary }
        MouseArea {
          anchors.fill: parent
          onPressed: mouse => parent.set(mouse.x / width)
          onPositionChanged: mouse => { if (pressed) parent.set(mouse.x / width); }
        }
      }
    }
  }
}
