import QtQuick

// Time and date at the top of the lock screen; kept quiet so the block stays the focus.
Column {
  id: root
  spacing: 2
  opacity: 0.8

  property date now: new Date()
  Timer { interval: 1000; running: root.visible; repeat: true; onTriggered: root.now = new Date() }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    text: Qt.formatTime(root.now, Prefs.clock12h ? "h:mm AP" : "hh:mm")
    color: Theme.on_surface
    font { family: Theme.fontDisplay; pixelSize: 54; weight: Font.DemiBold }
  }
  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    text: Qt.formatDate(root.now, "dddd d MMMM")
    color: Theme.on_surface
    font { family: Theme.fontTag; pixelSize: 16 }
  }
}
