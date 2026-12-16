pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Night light state, and the schedule that follows the hour while auto mode is on.
Singleton {
  id: root

  property bool on: false
  property bool auto: false
  property int temp: 4000

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/raccon-nightlight"

  function refresh() { if (!status.running) status.running = true; }

  function run(arg) {
    Quickshell.execDetached([root.bin, arg]);
    later.restart();
  }

  Process {
    id: status
    command: [root.bin, "status"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          const s = JSON.parse(text);
          root.on = !!s.on;
          root.auto = !!s.auto;
          root.temp = s.temp | 0;
        } catch (_) {}
      }
    }
  }

  // Lets the script finish before status is read back.
  Timer { id: later; interval: 400; running: true; onTriggered: root.refresh() }
  Timer { interval: 600000; running: root.auto; repeat: true; onTriggered: root.run("auto") }
}
