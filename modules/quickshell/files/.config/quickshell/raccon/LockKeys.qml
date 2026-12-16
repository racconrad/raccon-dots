import QtQuick

// Keypad drawn inside the lock surface: a session lock hides every external on-screen keyboard.
// shortcut: US letters, digits and ASCII symbols only; add rows if a password needs more.
Item {
  id: root

  required property var lock
  required property TextInput field
  property bool open: false
  property bool shift: false
  property bool symbols: false
  visible: Prefs.lockKeypad
  onVisibleChanged: if (!visible) open = false
  readonly property real reach: pad.height + 92
  readonly property var rows: symbols
    ? ["!@#$%^&*()", "-_=+[]{};:", "'\",.<>/?", "\\|`~"]
    : ["1234567890", "qwertyuiop", "asdfghjkl", "zxcvbnm"]
  readonly property real keyW: Math.min(64, (width - 120) / 10)

  function press(ch) {
    if (!field.enabled) return;
    field.text += root.shift ? ch.toUpperCase() : ch;
    root.shift = false;
  }

  function erase() {
    if (field.enabled) field.text = field.text.slice(0, -1);
  }

  CutButton {
    anchors { right: parent.right; bottom: parent.bottom; margins: 20 }
    width: 52; height: 44
    icon: "󰌌"; iconSize: 20; active: root.open; tone: "primary"
    Accessible.name: root.open ? "Hide the keypad" : "Show the keypad"
    onClicked: root.open = !root.open
  }

  Column {
    id: pad
    visible: root.open
    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 76 }
    spacing: 6

    Repeater {
      model: root.rows
      Row {
        id: line
        required property string modelData
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        Repeater {
          model: line.modelData.split("")
          CutButton {
            required property string modelData
            width: root.keyW; height: 42
            text: root.shift ? modelData.toUpperCase() : modelData
            onClicked: root.press(modelData)
          }
        }
      }
    }

    Row {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 6
      CutButton { width: root.keyW * 1.6; height: 42; text: "Shift"; active: root.shift; onClicked: root.shift = !root.shift }
      CutButton { width: root.keyW * 1.6; height: 42; text: root.symbols ? "abc" : "#+="; onClicked: root.symbols = !root.symbols }
      CutButton { width: root.keyW * 3; height: 42; text: "Space"; onClicked: root.press(" ") }
      CutButton { width: root.keyW * 1.6; height: 42; text: "⌫"; onClicked: root.erase() }
      CutButton { width: root.keyW * 1.6; height: 42; text: "Enter"; tone: "primary"; onClicked: root.lock.submit() }
    }
  }
}
