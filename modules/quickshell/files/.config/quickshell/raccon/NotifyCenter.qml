import QtQuick
import QtQuick.Layouts
import Quickshell

// Notification history grouped by application.
Overlay {
  id: root

  title: "NOTIFICATIONS"
  cardWidth: 400
  onCloseRequested: Notify.centerOpen = false

  RowLayout {
    width: parent.width
    spacing: 8
    CutButton { text: Notify.dnd ? "Do not disturb: on" : "Do not disturb: off"; active: Notify.dnd; tone: "tertiary"; onClicked: Notify.toggleDnd() }
    Item { Layout.fillWidth: true }
    CutButton { text: "Clear all"; enabled: Notify.count > 0; onClicked: Notify.clear() }
  }

  Text {
    visible: Notify.count === 0
    text: "No notifications"
    color: Theme.on_surface_variant; font { family: Theme.fontDisplay; pixelSize: 14 }
  }

  Flickable {
    width: parent.width
    height: Math.min(list.implicitHeight, root.height - 220)
    contentHeight: list.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: list
      width: parent.width - Theme.shadowOffset
      spacing: 12
      Repeater {
        model: Notify.groups
        Column {
          id: group
          required property var modelData
          property bool expanded: false
          width: list.width
          spacing: 8
          RowLayout {
            width: parent.width
            Sticker { text: group.modelData.app + " (" + group.modelData.items.length + ")"; tone: "secondary" }
            Item { Layout.fillWidth: true }
            CutButton {
              visible: group.modelData.items.length > 3
              text: group.expanded ? "Less" : "More"
              onClicked: group.expanded = !group.expanded
            }
            CutButton { text: "Clear"; onClicked: Notify.clear(group.modelData.items) }
          }
          Repeater {
            model: group.expanded ? group.modelData.items : group.modelData.items.slice(0, 3)
            NotifyCard { required property var modelData; n: modelData; width: group.width }
          }
        }
      }
    }
  }
}
