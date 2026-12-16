import QtQuick
import Quickshell

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  readonly property var paperColors: Theme.tone("paper")

  function toggleVpn() {
    // Tunnels NetworkManager does not own (Tailscale) cannot be switched here.
    if (!NetState.firstVpn) {
      Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/desktop-panel", "connections"]);
      return;
    }
    Quickshell.execDetached(["nmcli", "connection", NetState.vpnActive ? "down" : "up", NetState.firstVpn]);
  }

  // Speeds are sampled only while the tooltip can be read.
  HoverHandler { onHoveredChanged: NetState.watching = hovered }

  width: 30
  height: 30
  implicitWidth: width
  implicitHeight: height
  tip: NetState.label + "\nDownload " + NetState.downText + " · Upload " + NetState.upText
    + (NetState.vpnActive ? "\nVPN connected" + (NetState.vpnName ? ": " + NetState.vpnName : "") : "\nVPN off")
    + "\n" + (NetState.firstVpn ? "Click to " + (NetState.vpnActive ? "disconnect" : "connect") + " the VPN · right-click for connections" : "Click for connections")
  radius: Math.min(width, height) / 2
  bare: true
  tilt: 0

  // The tunnel is only a dot on the Wi-Fi glyph; its name and the speeds live in the tooltip.
  Text {
    id: glyph
    anchors.centerIn: parent
    text: "\uebea"
    font.family: root.iconFont; font.pixelSize: 15
    color: root.paperColors.fg
  }
  Rectangle {
    visible: NetState.vpnActive
    anchors { left: glyph.right; top: glyph.top; leftMargin: -2 }
    width: 6; height: 6; radius: 3; antialiasing: true
    color: Theme.primary
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => {
      if (mouse.button === Qt.RightButton) Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/desktop-panel", "connections"]);
      else root.toggleVpn();
    }
  }
}
