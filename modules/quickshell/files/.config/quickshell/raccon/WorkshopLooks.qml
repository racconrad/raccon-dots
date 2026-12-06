import QtQuick
import "LookPresets.js" as Looks

// Whole looks in one click: shape, depth, motion, bar and windows together.
Grid {
  id: root
  columns: 3
  spacing: 18
  readonly property real cell: (width - spacing * 2 - 10) / 3
  readonly property var mine: Theme.settings.my_look
  readonly property var looks: Looks.PRESETS.concat([{ name: "Mine", note: mine ? "Your saved look" : "Tap to keep what you have now", values: mine ?? null }])

  function save() { Theme.merge({ my_look: Looks.snapshot(Theme.settings), look: "Mine" }); }

  Repeater {
    model: root.looks
    MosaicTile {
      required property var modelData
      required property int index
      width: root.cell; height: 190
      title: modelData.name
      tone: Theme.settings.look === modelData.name ? "primary" : ["secondary", "tertiary"][index % 2]
      icon: String.fromCodePoint([0xf0493, 0xf0590, 0xf0e5f, 0xf04c3, 0xf04fe, 0xf0193][index]); iconFont: Theme.fontMono
      radii: [[34, 8, 34, 8], [60, 60, 60, 60], [4, 4, 4, 4], [8, 44, 8, 44], [24, 24, 4, 24], [44, 8, 24, 8]][index]
      tilt: [-1.2, 0.8, -0.6, 1.2, -0.8, 0.6][index]
      onTriggered: {
        if (!modelData.values) return root.save();
        const values = Looks.patch(modelData);
        values.look = modelData.name;
        Theme.merge(values);
        WindowLook.apply();
      }
      Text {
        x: 16; y: 62; width: parent.width - 32; wrapMode: Text.Wrap
        text: parent.modelData.note + (Theme.settings.look === parent.modelData.name ? "  \u2022 chosen" : "")
        color: Theme.tone(parent.tone).fg; font { family: Theme.fontTag; pixelSize: 12 }
      }
    }
  }

  CutButton { text: "Save current as Mine"; tone: "primary"; height: 44; width: root.cell; onClicked: root.save() }
}
