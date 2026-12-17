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
      ConfigPill {
        required property var modelData
        height: 32
        rest: Theme.surface_container_highest
        text: modelData ? modelData.text : ""
        active: modelData !== undefined && root.value === modelData.value
        onClicked: if (modelData) root.picked(modelData.value)
      }
    }
  }
}
