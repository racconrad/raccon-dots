import QtQuick

// Segmented selector: one option is always active, so the current value is never hidden behind a click.
// Options are { value, label } (or { value, text }).
Rectangle {
  id: root

  property var options: []
  property var current
  property bool stretch: false
  signal picked(var value)

  implicitWidth: strip.implicitWidth + 8; implicitHeight: 32
  radius: height / 2; antialiasing: true
  color: Theme.surface_container_high

  Row {
    id: strip
    anchors.centerIn: parent
    spacing: 2

    Repeater {
      model: root.options

      ConfigPill {
        required property var modelData
        width: root.stretch ? (root.width - 8 - (root.options.length - 1) * 2) / root.options.length : implicitWidth
        text: modelData.label ?? modelData.text
        active: modelData.value === root.current
        onClicked: root.picked(modelData.value)
      }
    }
  }
}

