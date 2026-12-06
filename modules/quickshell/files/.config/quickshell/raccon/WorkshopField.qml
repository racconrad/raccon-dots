import QtQuick

// A single line of text in a pill; Enter confirms.
Rectangle {
  id: root

  property alias text: input.text
  property string placeholder: ""
  signal accepted

  implicitHeight: 34
  radius: height / 2; antialiasing: true
  color: Theme.surface_container_highest
  border.width: input.activeFocus ? 2 : 0; border.color: Theme.primary

  TextInput {
    id: input
    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
    verticalAlignment: TextInput.AlignVCenter
    clip: true; selectByMouse: true; activeFocusOnTab: true
    color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14 }
    onAccepted: root.accepted()
    Accessible.name: root.placeholder
    Text { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: root.placeholder; color: Theme.on_surface_variant; font: input.font }
  }
}
