import QtQuick
import QtQuick.Layouts

// One preference: icon chip, name and state on the left, its control (switch, selector, tag) on the right.
// Rows with `clickable` act as a whole; rows holding a selector keep the click for the selector.
Rectangle {
  id: root

  property string label: ""
  property string state_: ""
  property string icon: ""
  property bool on: false
  property bool clickable: true
  // The control moves under the text and spans the row (selectors with several options).
  property bool stacked: false
  default property alias control: slot.data
  signal triggered

  implicitHeight: grid.implicitHeight + 10
  radius: 14; antialiasing: true
  color: area.containsMouse && root.clickable ? Qt.alpha(Theme.primary, 0.16) : Theme.surface_container_highest
  Behavior on color { enabled: Theme.animations; ColorAnimation { duration: Theme.motionFast } }
  activeFocusOnTab: clickable
  border.width: activeFocus ? 2 : 0; border.color: Theme.on_surface
  Keys.onReturnPressed: if (clickable) triggered()
  Keys.onSpacePressed: if (clickable) triggered()
  Accessible.role: Accessible.Button
  Accessible.name: label + (state_ ? ": " + state_ : "")

  MouseArea {
    id: area
    anchors.fill: parent; hoverEnabled: true
    cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: if (root.clickable) root.triggered()
  }

  GridLayout {
    id: grid
    anchors { fill: parent; leftMargin: 10; rightMargin: 12; topMargin: 5; bottomMargin: 5 }
    columns: 3; columnSpacing: 10; rowSpacing: 6

    Rectangle {
      Layout.preferredWidth: 28; Layout.preferredHeight: 28
      radius: 14; antialiasing: true
      color: root.on ? Theme.tone("primary").bg : Theme.surface_container_high
      Text {
        anchors.centerIn: parent
        text: root.icon
        color: root.on ? Theme.tone("primary").fg : Theme.on_surface
        font { family: Theme.fontMono; pixelSize: 17 }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      Text {
        Layout.fillWidth: true; text: root.label; elide: Text.ElideRight
        color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 }
      }
      Text {
        Layout.fillWidth: true; visible: root.state_.length > 0
        text: root.state_; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
        color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 12 }
      }
    }

    Item {
      id: slot
      Layout.row: root.stacked ? 1 : 0
      Layout.column: root.stacked ? 0 : 2
      Layout.columnSpan: root.stacked ? 3 : 1
      Layout.fillWidth: root.stacked
      Layout.alignment: Qt.AlignVCenter
      implicitWidth: root.stacked ? 0 : childrenRect.width
      implicitHeight: childrenRect.height
    }
  }
}
