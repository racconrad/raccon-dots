import QtQuick
import Quickshell
import Quickshell.Io

// The music indicator: pick a style, tune it, or drop in your own as a .qml file.
Row {
  id: root
  spacing: 14
  readonly property real half: (width - spacing) / 2
  readonly property string folder: Quickshell.env("HOME") + "/.config/raccon/visualizers"
  property var userStyles: []
  readonly property string example: "import QtQuick\n\n// values: 0 to 1 per band, colors: palette colours, barWidth, active.\nRow {\n  property var values: []\n  property var colors: []\n  property int barWidth: 4\n  property bool active: false\n  spacing: 2\n  Repeater {\n    model: parent.values.length\n    Rectangle {\n      required property int index\n      width: parent.barWidth; height: 3 + parent.height * parent.values[index] * 0.8\n      anchors.verticalCenter: parent.verticalCenter\n      radius: 2; color: parent.colors[index % parent.colors.length]\n    }\n  }\n}\n"

  Process {
    running: true
    command: ["sh", "-c", 'ls -1 "$1" 2>/dev/null', "sh", root.folder]
    stdout: StdioCollector {
      onStreamFinished: root.userStyles = text.split("\n").filter(f => /^[\w.-]+\.qml$/.test(f)).map(f => ({ value: f.slice(0, -4), text: f.slice(0, -4) }))
    }
  }

  Column {
    width: root.half
    spacing: 14
    WorkshopCard {
      width: parent.width; title: "STYLE"
      Spectrum { active: true; height: 32; width: 160 }
      WorkshopChoice {
        width: parent.width; label: "Shape"
        options: [
          { value: "bars", text: "Bars" }, { value: "mirror", text: "Mirror" }, { value: "dots", text: "Dots" },
          { value: "beam", text: "Beams" }, { value: "pulse", text: "Pulse" }
        ].concat(root.userStyles, Plugins.visualizers)
        value: Prefs.vizStyle
        onPicked: v => Theme.setting("viz_style", v)
      }
      WorkshopChoice {
        width: parent.width; label: "Colour"
        options: [
          { value: "mixed", text: "Mixed" }, { value: "primary", text: "Primary" }, { value: "secondary", text: "Secondary" },
          { value: "tertiary", text: "Tertiary" }, { value: "text", text: "Text" }
        ]
        value: Prefs.vizTone
        onPicked: v => Theme.setting("viz_tone", v)
      }
    }
    WorkshopCard {
      width: parent.width; title: "SIZE"; tone: "secondary"
      WorkshopSlider { width: parent.width; label: "Bands"; from: 4; to: 12; value: Prefs.vizBands; onMoved: v => Theme.setting("viz_bands", v) }
      WorkshopSlider { width: parent.width; label: "Band width"; from: 2; to: 8; value: Prefs.vizWidth; suffix: " px"; onMoved: v => Theme.setting("viz_width", v) }
    }
  }

  WorkshopCard {
    width: root.half; title: "YOUR STYLES"; tone: "tertiary"
    Text {
      width: parent.width; wrapMode: Text.WordWrap
      text: "A style is a .qml file in ~/.config/raccon/visualizers. It gets values (0 to 1 per band), colors, barWidth and active, and fills its own height. It runs inside the shell, so only add files you trust."
      color: Theme.on_surface; font { family: Theme.fontTag; pixelSize: 13 }
    }
    Row {
      spacing: 10
      CutButton { text: "Open folder"; onClicked: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && xdg-open "$1"', "sh", root.folder]) }
      CutButton {
        text: "Add an example"; tone: "secondary"
        onClicked: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && [ -e "$1/ribbon.qml" ] || printf "%s" "$2" > "$1/ribbon.qml"', "sh", root.folder, root.example])
      }
    }
  }
}
