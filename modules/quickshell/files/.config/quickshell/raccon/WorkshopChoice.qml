import QtQuick

// One setting with a few named values, all visible at once.
Column {
  id: root

  property string label: ""
  property var options: []
  property var value
  signal picked(var value)

  spacing: 8

  Text { visible: root.label !== ""; text: root.label; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
  Flow {
    width: root.width
    spacing: 6
    Repeater {
      model: root.options
      CutButton {
        required property var modelData
        height: 32
        text: modelData.text
        active: root.value === modelData.value
        tone: active ? "primary" : "paper"
        Accessible.name: root.label + ": " + modelData.text
        onClicked: root.picked(modelData.value)
      }
    }
  }
}
