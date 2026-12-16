pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One sampler for every bar and panel. CPU is the load since the previous sample, not since boot.
Singleton {
  id: root

  property int cpu: 0
  // The last 30 processor samples, one every 2 s.
  property var history: Array(30).fill(0)
  property int mem: 0
  property int temp: 0
  property int diskRoot: 0
  property int diskHome: 0
  property real lastBusy: 0
  property real lastTotal: 0

  Process {
    running: true
    command: ["sh", "-c", `while :; do
      set -- $(awk '/^cpu /{print $2+$3+$4+$7+$8, $2+$3+$4+$5+$6+$7+$8}' /proc/stat)
      m=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{print int((t-a)*100/t)}' /proc/meminfo)
      t=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | sort -n | awk 'END{print int($1/1000)}')
      d=$(df --output=pcent / "$HOME" | awk 'NR>1{gsub(/[ %]/,""); printf "%s ", $0}')
      echo "$1 $2 $m \${t:-0} $d"
      sleep 2
    done`]
    stdout: SplitParser {
      onRead: line => {
        const p = line.trim().split(" ").map(Number);
        if (p.length < 6 || p.some(isNaN)) return;
        const total = p[1] - root.lastTotal;
        if (root.lastTotal > 0 && total > 0) {
          root.cpu = Math.round((p[0] - root.lastBusy) * 100 / total);
          root.history = root.history.slice(1).concat(root.cpu);
        }
        root.lastBusy = p[0];
        root.lastTotal = p[1];
        root.mem = p[2];
        root.temp = p[3];
        root.diskRoot = p[4];
        root.diskHome = p[5];
      }
    }
  }
}
