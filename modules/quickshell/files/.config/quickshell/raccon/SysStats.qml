pragma Singleton
import QtQuick
import QtQml.Models
import Quickshell
import Quickshell.Io

// One sampler for every bar and panel, reading /proc directly so nothing is spawned per sample.
// CPU is the load since the previous sample, not since boot.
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
  property var zonePaths: []

  function sampleCpu(text) {
    const v = text.slice(0, text.indexOf("\n")).trim().split(/\s+/).slice(1).map(Number);
    const busy = v[0] + v[1] + v[2] + v[5] + v[6];
    const total = busy + v[3] + v[4];
    if (root.lastTotal > 0 && total > root.lastTotal) {
      root.cpu = Math.round((busy - root.lastBusy) * 100 / (total - root.lastTotal));
      root.history = root.history.slice(1).concat(root.cpu);
    }
    root.lastBusy = busy;
    root.lastTotal = total;
  }

  function sampleMemory(text) {
    const total = /MemTotal:\s+(\d+)/.exec(text), free = /MemAvailable:\s+(\d+)/.exec(text);
    if (total && free) root.mem = Math.floor((total[1] - free[1]) * 100 / total[1]);
  }

  // Pulled by the timer and read on the spot: preloading or async reads keep a thread pool alive,
  // which costs about 20 MB for a few bytes of /proc.
  component Probe: FileView {
    preload: false
    blockAllReads: true
    printErrors: false
    function read() { reload(); return text(); }
  }

  Probe { id: processor; path: "/proc/stat" }
  Probe { id: memory; path: "/proc/meminfo" }

  Instantiator {
    id: zones
    model: root.zonePaths
    delegate: Probe {
      required property string modelData
      path: modelData
    }
  }

  Process {
    running: true
    command: ["sh", "-c", "ls /sys/class/thermal/thermal_zone*/temp 2>/dev/null"]
    stdout: StdioCollector { onStreamFinished: root.zonePaths = text.split("\n").filter(p => p) }
  }

  Process {
    id: disk
    command: ["df", "--output=pcent", "/", Quickshell.env("HOME")]
    stdout: StdioCollector {
      onStreamFinished: {
        const used = text.trim().split("\n").slice(1).map(line => parseInt(line));
        if (used.length < 2 || used.some(isNaN)) return;
        root.diskRoot = used[0];
        root.diskHome = used[1];
      }
    }
  }

  Timer {
    interval: 2000; running: true; repeat: true; triggeredOnStart: true
    onTriggered: {
      root.sampleCpu(processor.read());
      root.sampleMemory(memory.read());
      let hottest = 0;
      for (let i = 0; i < zones.count; i++)
        hottest = Math.max(hottest, Math.floor(Number(zones.objectAt(i).read()) / 1000));
      root.temp = hottest;
    }
  }

  // Disk use moves slowly and needs a program to read.
  Timer { interval: 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: disk.running = true }
}
