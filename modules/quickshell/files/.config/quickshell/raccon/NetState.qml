pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "NetRules.js" as Rules

// Shared by every bar: connections are read when the kernel reports an address or route change,
// and speeds only while someone is looking at them.
Singleton {
  id: root

  property bool watching: false
  property string label: "Offline"
  property bool vpnActive: false
  property string vpnName: ""
  property string firstVpn: ""
  property string downText: "0B"
  property string upText: "0B"
  property var last: null

  function parse(text) {
    const sec = text.split("---");
    if (sec.length < 3) return;
    root.vpnActive = /^(vpn|wireguard|tun)/im.test(sec[0]);
    let label = "", tunnel = "", vpn = "";
    for (const line of sec[1].trim().split("\n")) {
      const p = line.split(":");
      if (/^(vpn|wireguard|tun)$/.test(p[0]) && p[1] && !tunnel) tunnel = p[1];
      if (p[0] === "802-11-wireless" && p[1]) { label = p[1]; break; }
      if (p[0] === "802-3-ethernet" && !label) label = "Wired";
    }
    for (const line of sec[2].trim().split("\n")) {
      const p = line.split(":");
      if (p.length >= 2 && /(vpn|wireguard)/i.test(p[1])) { vpn = p[0]; break; }
    }
    root.label = label || "Offline";
    root.vpnName = tunnel;
    root.firstVpn = vpn;
  }

  function sample() {
    const now = Rules.counters(traffic.text(), Rules.defaultInterface(route.text()));
    if (now && root.last) {
      root.downText = Rules.speed(now.rx - root.last.rx);
      root.upText = Rules.speed(now.tx - root.last.tx);
    }
    root.last = now;
  }

  onWatchingChanged: {
    if (watching) settle.start();
    else root.last = null;
  }

  Process {
    id: monitor
    running: true
    command: ["ip", "monitor", "address", "route"]
    // start, not restart: a steady stream of lease renewals must not postpone the read forever.
    stdout: SplitParser { onRead: settle.start() }
    onExited: revive.start()
  }
  Timer { id: revive; interval: 30000; onTriggered: { monitor.running = true; settle.start(); } }
  Timer { id: settle; interval: 500; running: true; onTriggered: status.running = true }

  Process {
    id: status
    command: ["sh", "-c", "nmcli -t -f TYPE,STATE connection show --active 2>/dev/null; echo '---'; nmcli -t -f TYPE,NAME connection show --active 2>/dev/null; echo '---'; nmcli -t -f NAME,TYPE connection show 2>/dev/null"]
    stdout: StdioCollector { onStreamFinished: root.parse(text) }
  }

  // Same reasoning as SysStats: read on demand, never preloaded.
  FileView { id: route; path: "/proc/net/route"; preload: false; blockAllReads: true }
  FileView { id: traffic; path: "/proc/net/dev"; preload: false; blockAllReads: true }
  Timer {
    interval: 1000; running: root.watching; repeat: true; triggeredOnStart: true
    onTriggered: { route.reload(); traffic.reload(); root.sample(); }
  }
}
