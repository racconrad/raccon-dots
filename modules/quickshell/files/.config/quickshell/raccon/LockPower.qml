import QtQuick
import Quickshell

// Powers the machine off from the lock screen. Two clicks, so a stray one does nothing.
CutButton {
  id: root

  property bool armed: false

  height: 44
  width: armed ? 160 : 52
  icon: String.fromCodePoint(0xf0425); iconSize: 20
  text: armed ? "Shut down?" : ""
  tone: armed ? "error" : "paper"
  Accessible.name: armed ? "Confirm shut down" : "Shut down"
  onClicked: {
    if (!armed) { armed = true; disarm.restart(); return; }
    Quickshell.execDetached(["systemctl", "poweroff"]);
  }
  Timer { id: disarm; interval: 4000; onTriggered: root.armed = false }
}
