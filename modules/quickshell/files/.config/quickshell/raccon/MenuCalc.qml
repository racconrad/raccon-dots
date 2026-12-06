import QtQuick

// The answer to a sum or conversion typed in the search box.
Rectangle {
  id: root

  property string result: ""
  signal copied

  implicitHeight: 64
  antialiasing: true
  topLeftRadius: 24; bottomRightRadius: 24; topRightRadius: 6; bottomLeftRadius: 6
  color: Theme.tone("primary").bg

  Text {
    anchors { left: parent.left; right: hint.left; leftMargin: 18; rightMargin: 12; verticalCenter: parent.verticalCenter }
    text: "= " + root.result
    textFormat: Text.PlainText; elide: Text.ElideRight
    color: Theme.tone("primary").fg
    font { family: Theme.fontDisplay; pixelSize: 26; weight: 900 }
  }
  Text {
    id: hint
    anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
    text: "Enter to copy"
    color: Theme.tone("primary").fg
    font { family: Theme.fontTag; pixelSize: 12 }
  }
  MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.copied() }
}
