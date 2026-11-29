import QtQuick

// Eva glyphs only render in the icon font, so each reading pairs an icon with a mono value.
Item {
  id: root
  property string iconFont: "Eva-Icons"
  property string glyph
  property string value
  property color tint: Theme.tone("paper").fg
  signal clicked

  implicitWidth: content.width
  implicitHeight: content.height

  Row {
    id: content
    spacing: 3

    Text {
      text: root.glyph
      font.family: root.iconFont
      font.pixelSize: 13
      color: root.tint
    }
    Text {
      text: root.value
      font.family: Theme.fontMono
      font.pixelSize: 12
      color: root.tint
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: root.clicked()
  }
}
