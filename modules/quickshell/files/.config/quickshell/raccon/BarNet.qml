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
  property string firstVpn: ""

  readonly property var paperColors: Theme.tone("paper")
  readonly property var primaryColors: Theme.tone("primary")

  function toggleVpn() {
    if (!root.firstVpn) {
      Quickshell.execDetached(["notify-send", "-a", "raccon-net", "VPN", "No VPN connection configured"]);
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
        root.vpnActive = /(vpn|wireguard)/i.test(sec[0]);
        let lbl = "";
        for (const line of String(sec[1]).trim().split("\n")) {
          const p = String(line).split(":");
          if (p[0] === "802-11-wireless" && p[1]) { lbl = p[1]; break; }
          if (p[0] === "802-3-ethernet" && !lbl) lbl = "Wired";
        }
        root.netLabel = lbl || "Offline";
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

  HoverHandler { id: hh }

  // Collapsed to the two arrows; the speeds and the network name open on hover.
  readonly property bool details: hh.hovered && !Theme.barVertical
  width: Theme.barVertical ? 30 : content.width + 16
  Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
  height: Theme.barVertical ? content.height + 12 : 30
  implicitWidth: width
  implicitHeight: height
  fill: root.vpnActive ? root.primaryColors.bg : root.paperColors.bg
  ink: Theme.ink
  shadowColor: root.vpnActive ? Theme.primary : Theme.shadowColor
  border: Theme.border
  shadowOffset: 4
  radius: Math.min(width, height) / 2
  bare: !root.vpnActive
  tilt: 0

  Grid {
    id: content
    anchors.centerIn: parent
    columns: Theme.barVertical ? 1 : 32
    spacing: Theme.barVertical ? 2 : 5
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    Repeater {
      model: [{ glyph: "\uea14", speed: root.downText }, { glyph: "\uea26", speed: root.upText }]
      Row {
        required property var modelData
        spacing: 2
        Text {
          text: modelData.glyph
          font.family: root.iconFont; font.pixelSize: 13
          color: root.vpnActive ? root.primaryColors.fg : root.paperColors.fg
          anchors.verticalCenter: parent.verticalCenter
        }
        Text {
          visible: root.details
          text: modelData.speed
          font.family: Theme.fontMono; font.pixelSize: 11
          color: root.vpnActive ? root.primaryColors.fg : root.paperColors.fg
          anchors.verticalCenter: parent.verticalCenter
        }
      }
    }

    Text {
      visible: root.details
      text: root.netLabel
      font.family: Theme.fontDisplay
      font.pixelSize: 11
      color: root.vpnActive ? root.primaryColors.fg : root.paperColors.fg
    }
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
