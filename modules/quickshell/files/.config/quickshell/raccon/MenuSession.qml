import QtQuick
import QtQuick.Layouts

// Session actions as one column of labelled rows. The first tap arms an action, a second tap on the same icon confirms it.
Item {
  id: root

  property string confirmation: ""
  property bool busy: false
  readonly property alias firstAction: row.firstTile
  readonly property var choices: [
    { id: "lock", text: "Lock", glyph: "", tone: "tertiary", shape: 1 },
    { id: "suspend", text: "Suspend", glyph: "", tone: "secondary", shape: 0 },
    { id: "logout", text: "Log out", glyph: "", tone: "primary", shape: 2 },
    { id: "reboot", text: "Restart", glyph: "", tone: "tertiary", shape: 0 },
    { id: "poweroff", text: "Shut down", glyph: "", tone: "primary", shape: 3 }
  ]
  readonly property var armedChoice: choices.find(choice => choice.id === root.confirmation) ?? null
  signal backRequested
  signal confirmRequested(string action)
  signal commandRequested(var args)

  property Item lastChoice: null
  function restoreFocus() { if (lastChoice) lastChoice.forceActiveFocus(Qt.TabFocusReason); }

  implicitWidth: 302
  implicitHeight: col.implicitHeight

  Column {
    id: col
    anchors { left: parent.left; right: parent.right; top: parent.top }
    spacing: 10

    Sticker { text: "SESSION"; tone: "paper" }

    Column {
      id: row
      width: col.width
      spacing: 8
      property Item firstTile: tiles.itemAt(0)

      Repeater {
        id: tiles
        model: root.choices
        SessionTile {
          id: tile
          required property var modelData
          required property int index
          objectName: "menuSession-" + modelData.id
          PopIn { target: tile; mode: "fly"; delay: 30 + index * 50; from: 0.95; dx: 50; spin: 0 }
          width: row.width
          height: 48
          enabled: !root.busy
          opacity: enabled ? 1 : 0.45
          horizontal: true
          icon: modelData.glyph
          iconFont: Theme.iconFont
          title: modelData.text
          tone: modelData.tone
          shape: modelData.shape
          danger: true
          armed: modelData.id === root.confirmation
          onTriggered: {
            if (modelData.id === "lock")
              root.commandRequested(["shortcut", "lock"]);
            else if (armed)
              root.commandRequested(["session-action", modelData.id]);
            else {
              root.lastChoice = tile;
              root.confirmRequested(modelData.id);
            }
          }
        }
      }
    }

    Text {
      width: col.width
      visible: root.armedChoice !== null && !root.busy
      text: root.armedChoice ? root.armedChoice.text + "? Tap again to confirm · Esc cancels" : ""
      color: Theme.error
      elide: Text.ElideRight
      font { family: Theme.fontTag; pixelSize: 12; weight: Font.Bold }
    }
  }
}
