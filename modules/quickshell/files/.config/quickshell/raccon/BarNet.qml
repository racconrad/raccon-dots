import QtQuick
import Quickshell
import Quickshell.Io

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  property string downText: "0B"
  property string upText: "0B"
  property string netLabel: "Offline"
  property bool vpnActive: false
  property string vpnName: ""
  property string firstVpn: ""

  readonly property var paperColors: Theme.tone("paper")

  function toggleVpn() {
    // Tunnels NetworkManager does not own (Tailscale) cannot be switched here.
    if (!root.firstVpn) {
      Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/desktop-panel", "connections"]);
      return;
    }
    Quickshell.execDetached(["nmcli", "connection", root.vpnActive ? "down" : "up", root.firstVpn]);
  }

  Process {
    id: speedProc
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-netspeed"]
    stdout: SplitParser {
      onRead: line => {
        const p = line.trim().split(/\s+/);
        if (p.length >= 5) { root.downText = p[3]; root.upText = p[4]; }
      }
    }
  }

  Process {
    id: statusProc
    command: ["sh", "-c", "nmcli -t -f TYPE,STATE connection show --active 2>/dev/null; echo '---'; nmcli -t -f TYPE,NAME connection show --active 2>/dev/null; echo '---'; nmcli -t -f NAME,TYPE connection show 2>/dev/null"]
    stdout: StdioCollector {
      onStreamFinished: {
        const sec = String(text).split("---");
        if (sec.length < 3) return;
        root.vpnActive = /^(vpn|wireguard|tun)/im.test(sec[0]);
        let lbl = "";
        let tunnel = "";
        for (const line of String(sec[1]).trim().split("\n")) {
          const p = String(line).split(":");
          if (/^(vpn|wireguard|tun)$/.test(p[0]) && p[1] && !tunnel) tunnel = p[1];
          if (p[0] === "802-11-wireless" && p[1]) { lbl = p[1]; break; }
          if (p[0] === "802-3-ethernet" && !lbl) lbl = "Wired";
        }
        root.netLabel = lbl || "Offline";
        root.vpnName = tunnel;
        let vpn = "";
        for (const line of String(sec[2]).trim().split("\n")) {
          const cp = String(line).split(":");
          if (cp.length >= 2 && /(vpn|wireguard)/i.test(cp[1])) { vpn = cp[0]; break; }
        }
        root.firstVpn = vpn;
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!speedProc.running) speedProc.running = true;
      if (!statusProc.running) statusProc.running = true;
    }
  }

  width: 30
  height: 30
  implicitWidth: width
  implicitHeight: height
  tip: root.netLabel + "\nDownload " + root.downText + " · Upload " + root.upText
    + (root.vpnActive ? "\nVPN connected" + (root.vpnName ? ": " + root.vpnName : "") : "\nVPN off")
    + "\n" + (root.firstVpn ? "Click to " + (root.vpnActive ? "disconnect" : "connect") + " the VPN · right-click for connections" : "Click for connections")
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
    visible: root.vpnActive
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
