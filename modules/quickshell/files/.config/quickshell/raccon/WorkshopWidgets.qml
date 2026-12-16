import QtQuick
import Quickshell

// The user's own bar widgets: one permission for all of them, then each is just a file.
Column {
  id: root
  spacing: 14

  readonly property string example: "{ \"icon\": \"\", \"command\": \"date +%H:%M\", \"interval\": 30, \"click\": \"xdg-open https://example.org\" }"

  WorkshopCard {
    width: parent.width; title: "YOUR WIDGETS"
    Text {
      width: parent.width; wrapMode: Text.WordWrap
      text: "A widget is a .json file in ~/.config/raccon/widgets. Its commands can do anything your user can, including deleting files, so only add ones you understand."
      color: Theme.on_surface; font { family: Theme.fontTag; pixelSize: 13 }
    }
    WorkshopSwitch {
      width: parent.width; label: "Run my widgets"
      checked: UserWidgets.allowed
      onToggled: on => Theme.setting("user_widgets", on)
    }
    Row {
      spacing: 10
      CutButton { text: "Open folder"; onClicked: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && xdg-open "$1"', "sh", UserWidgets.folder]) }
      CutButton {
        text: "Add an example"; tone: "secondary"
        onClicked: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && [ -e "$1/clock.json" ] || printf "%s\n" "$2" > "$1/clock.json"', "sh", UserWidgets.folder, root.example])
      }
    }
  }

  WorkshopCard {
    width: parent.width; title: "STATUS"; tone: "secondary"
    Text {
      visible: UserWidgets.ids.length === 0
      text: "No widget files yet."
      color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 13 }
    }
    Repeater {
      model: UserWidgets.ids
      WorkshopSwitch {
        required property string modelData
        readonly property var def: UserWidgets.defs[modelData] ?? ({})
        readonly property var output: UserWidgets.states[modelData] ?? ({})
        width: parent.width
        label: def.label || modelData.slice(7)
        hint: def.error || output.tooltip || def.command || ""
        checked: BarPieces.shown(modelData)
        onToggled: BarPieces.toggle(modelData)
      }
    }
  }
}
