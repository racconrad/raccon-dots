import QtQuick
import Quickshell

// Plugins: switch each on, tune its settings, open the folder or start from an example.
Column {
  id: root
  spacing: 14

  readonly property string example: "{\n  \"name\": \"Hello\",\n  \"description\": \"An example action and one setting.\",\n  \"launcher\": [{ \"title\": \"Say hello\", \"words\": \"hello greet\", \"glyph\": \"󰋜\", \"command\": [\"notify-send\", \"Hello\"] }],\n  \"settings\": [{ \"key\": \"loud\", \"label\": \"Loud greeting\", \"type\": \"switch\", \"default\": false }]\n}\n"

  WorkshopCard {
    width: parent.width; title: "PLUGINS"
    Text {
      width: parent.width; wrapMode: Text.WordWrap
      text: "A plugin is a folder in ~/.config/raccon/plugins with a plugin.json. It can add launcher actions, music styles (visualizers/Name.qml), settings of its own, and a main QML file that runs inside the shell (declare property var api, then use onApiChanged). Its commands and QML can do anything your user can, so only switch on plugins you understand."
      color: Theme.on_surface; font { family: Theme.fontTag; pixelSize: 13 }
    }
    Row {
      spacing: 10
      CutButton { text: "Open folder"; onClicked: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && xdg-open "$1"', "sh", Plugins.folder]) }
      CutButton { text: "Reload"; tone: "secondary"; onClicked: Plugins.reload() }
      CutButton {
        text: "Add an example"; tone: "tertiary"
        onClicked: {
          Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1/hello" && [ -e "$1/hello/plugin.json" ] || printf "%s" "$2" > "$1/hello/plugin.json"', "sh", Plugins.folder, root.example]);
          Qt.callLater(Plugins.reload);
        }
      }
    }
  }

  Text {
    visible: Plugins.ids.length === 0
    text: "No plugins yet."
    color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 13 }
  }

  Repeater {
    model: Plugins.ids
    WorkshopCard {
      id: card
      required property string modelData
      readonly property var def: Plugins.found[modelData]
      width: root.width; title: (def.name || modelData).toUpperCase(); tone: "secondary"
      Text {
        visible: text !== ""; width: parent.width; wrapMode: Text.WordWrap
        text: card.def.error || card.def.description
        color: card.def.error ? Theme.error : Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
      WorkshopSwitch {
        visible: !card.def.error
        width: parent.width; label: "Enabled"
        checked: Plugins.on(card.modelData)
        onToggled: Plugins.toggle(card.modelData)
      }
      Repeater {
        model: Plugins.on(card.modelData) ? card.def.settings : []
        Loader {
          id: control
          required property var modelData
          width: card.width - 40
          sourceComponent: modelData.type === "switch" ? sw : modelData.type === "choice" ? choice : slider
          Component { id: sw; WorkshopSwitch { label: control.modelData.label; checked: Plugins.value(card.modelData, control.modelData); onToggled: on => Plugins.write(card.modelData, control.modelData, on) } }
          Component {
            id: choice
            WorkshopChoice {
              label: control.modelData.label; options: control.modelData.options.map(o => ({ value: o, text: o }))
              value: Plugins.value(card.modelData, control.modelData); onPicked: v => Plugins.write(card.modelData, control.modelData, v)
            }
          }
          Component {
            id: slider
            WorkshopSlider {
              label: control.modelData.label; from: control.modelData.from; to: control.modelData.to
              value: Plugins.value(card.modelData, control.modelData); onMoved: v => Plugins.write(card.modelData, control.modelData, v)
            }
          }
        }
      }
    }
  }
}
