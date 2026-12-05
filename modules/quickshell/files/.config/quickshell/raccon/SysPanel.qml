import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Live load, weather and screen tools.
Overlay {
  id: root

  title: "SYSTEM"
  cardWidth: 520

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/"
  property var stats: null

  function grab(kind) {
    // The overlay must be gone before the region selector can see the screen.
    Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec \"$0\" \"$1\"", root.bin + "raccon-grab", kind]);
    root.closeRequested();
  }

  Process {
    id: poll
    command: [root.bin + "raccon-sys", "stats"]
    stdout: StdioCollector { onStreamFinished: { try { root.stats = JSON.parse(text); } catch (e) {} } }
  }
  Timer { interval: 2000; running: true; repeat: true; triggeredOnStart: true; onTriggered: if (!poll.running) poll.running = true }

  Meter { width: parent.width; label: "CPU"; value: (root.stats?.cpu ?? 0) + " %"; fraction: (root.stats?.cpu ?? 0) / 100 }
  Meter {
    width: parent.width; label: "Memory"
    value: root.stats ? root.stats.memory.used + " / " + root.stats.memory.total + " G" : ""
    fraction: root.stats ? root.stats.memory.used / root.stats.memory.total : 0
  }
  Meter {
    width: parent.width; label: "Disk"
    value: root.stats ? root.stats.disk.used + " / " + root.stats.disk.total + " G" : ""
    fraction: root.stats ? root.stats.disk.used / root.stats.disk.total : 0
  }
  Meter {
    width: parent.width; label: "Temperature"; visible: (root.stats?.temperature ?? 0) > 0
    value: (root.stats?.temperature ?? 0) + " °C"; fraction: (root.stats?.temperature ?? 0) / 100
  }
  Meter {
    width: parent.width; label: "Battery"; visible: Boolean(root.stats?.battery)
    value: (root.stats?.battery?.percent ?? 0) + " %"; fraction: (root.stats?.battery?.percent ?? 0) / 100
  }

  Repeater {
    model: root.stats?.processes ?? []
    InfoRow { required property var modelData; width: parent.width; label: modelData.cpu + " % CPU"; value: modelData.name }
  }

  SysWeather { width: parent.width }

  RowLayout {
    spacing: 10
    CutButton { text: "Pick colour"; tone: "primary"; onClicked: root.grab("color") }
    CutButton { text: "Copy text from screen"; tone: "secondary"; onClicked: root.grab("text") }
  }
}
