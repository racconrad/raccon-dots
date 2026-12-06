import QtQuick
import Quickshell

// The shell's own shape, depth, motion and colour.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  signal leaving

  function open(screen) {
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "toggle", screen]);
    root.leaving();
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "SHAPE"
      WorkshopSlider { width: parent.width; label: "Corner roundness"; from: 0; to: 150; step: 5; suffix: "%"; value: Math.round(Prefs.roundness * 100); onMoved: v => Theme.setting("ui_radius", v) }
      WorkshopSlider { width: parent.width; label: "Shadow depth"; from: 0; to: 10; suffix: " px"; value: Prefs.shadow; onMoved: v => Theme.setting("ui_shadow", v) }
    }
    WorkshopCard {
      width: parent.width; title: "MOTION"; tone: "secondary"
      WorkshopChoice {
        width: parent.width; label: "Shell animations"
        options: [{ value: "calm", text: "Calm" }, { value: "normal", text: "Normal" }, { value: "snappy", text: "Snappy" }]
        value: Theme.settings.ui_motion ?? "normal"
        onPicked: v => Theme.setting("ui_motion", v)
      }
    }
  }

  WorkshopCard {
    width: root.half; title: "COLOUR"; tone: "tertiary"
    Row {
      width: parent.width; spacing: 14
      Repeater {
        model: [{ id: "wallpaper", title: "Wallpaper", icon: 0xf0e09, tone: "primary" }, { id: "schemes", title: "Palette", icon: 0xf03d8, tone: "tertiary" }]
        MosaicTile {
          required property var modelData
          required property int index
          width: (parent.width - 22) / 2; height: 120
          title: modelData.title; tone: modelData.tone
          icon: String.fromCodePoint(modelData.icon); iconFont: Theme.fontMono
          radii: index ? [8, 30, 8, 30] : [30, 8, 30, 8]
          onTriggered: root.open(modelData.id)
        }
      }
    }
    Text { width: parent.width; wrapMode: Text.Wrap; text: "Every colour in the shell follows the wallpaper and palette you pick."; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 } }
  }
}
