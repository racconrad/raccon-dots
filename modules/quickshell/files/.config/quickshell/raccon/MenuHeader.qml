import QtQuick
import QtQuick.Layouts

RowLayout {
  id: root

  property string title: ""
  property string avatar: ""
  property bool avatarShown: true
  property string initial: ""
  property bool canEdit: true
  property bool editing: false
  signal editRequested()
  signal closeRequested()
  signal pageRequested(int page)

  spacing: 8

  // Sharp square avatar frame with thick ink border
  Item {
    id: avatar
    readonly property bool canMask: GraphicsInfo.api !== GraphicsInfo.Software
    Layout.preferredWidth: 38
    Layout.preferredHeight: 38
    visible: root.avatarShown

    // Hard accent shadow
    Rectangle {
      antialiasing: true
      x: 3; y: 3
      width: parent.width; height: parent.height
      color: Theme.shadowColor
      radius: Theme.radius
    }

    Rectangle {
      antialiasing: true
      anchors.fill: parent
      color: Theme.surface_container_high
      border.width: Theme.border
      border.color: Theme.ink
      radius: Theme.radius

      Text {
        anchors.centerIn: parent
        visible: img.status !== Image.Ready
        text: root.initial
        color: Theme.on_surface; font.family: Theme.fontDisplay; font.pixelSize: 20; font.weight: 800
      }

      Image {
        id: img
        anchors.fill: parent
        anchors.margins: Theme.border
        source: root.avatar ? "file://" + encodeURI(root.avatar).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""
        sourceSize.width: 38
        sourceSize.height: 38
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
      }

      MouseArea {
        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
        onClicked: root.pageRequested(10)
      }
    }
  }

  // Heading on one line: name, then the editing tag.
  RowLayout {
    Layout.fillWidth: true
    spacing: 8
    Text {
      Layout.maximumWidth: 260
      text: root.title
      textFormat: Text.PlainText
      elide: Text.ElideRight
      color: Theme.on_surface
      font.family: Theme.fontDisplay
      font.pixelSize: 24
      font.weight: 800
      font.letterSpacing: -0.4
    }
    Tag { visible: root.editing; text: "EDITING"; tone: "tertiary" }
    Item { Layout.fillWidth: true }
  }

  // Corner icons: power modes and session replace their old home tiles.
  MenuButton {
    glyphSize: 20
    padding: 5
    glyph: "󰓅"
    hint: "Power modes"
    onClicked: root.pageRequested(2)
  }

  MenuButton {
    glyphSize: 20
    padding: 5
    glyphFont: Theme.iconFont
    glyph: ""
    hint: "Session"
    onClicked: root.pageRequested(3)
  }

  MenuButton {
    glyphSize: 20
    padding: 5
    glyphFont: Theme.iconFont
    glyph: ""
    hint: "Config"
    onClicked: root.pageRequested(10)
  }

  MenuButton {
    visible: root.canEdit
    selected: root.editing
    glyphSize: 20
    padding: 5
    glyphFont: Theme.iconFont
    glyph: root.editing ? "" : ""
    hint: root.editing ? "Finish editing Home" : "Edit Home apps"
    onClicked: root.editRequested()
  }

  MenuButton {
    glyphSize: 20
    padding: 5
    glyphFont: Theme.iconFont
    glyph: ""
    hint: "Close · Esc"
    onClicked: root.closeRequested()
  }
}
