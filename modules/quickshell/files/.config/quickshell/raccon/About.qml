import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Which Raccoon this is, and on what machine.
Overlay {
  id: root

  title: "ABOUT RACCOON"
  cardWidth: 520

  readonly property string home: Quickshell.env("HOME")
  property var info: null
  readonly property var rows: info ? [
    ["Version", info.version + (info.commit ? "  (" + info.commit + ")" : "")],
    ["System", info.os], ["Kernel", info.kernel], ["Compositor", info.compositor], ["Shell", info.shell],
    ["Device", info.device + ", " + info.model], ["Processor", info.cpu], ["Graphics", info.gpu],
    ["Memory", info.memory.used + " / " + info.memory.total + " GiB"],
    ["Disk", info.disk.used + " / " + info.disk.total + " GB"], ["Uptime", info.uptime]
  ] : []

  function terminal(args) {
    Quickshell.execDetached([root.home + "/.local/bin/raccon-open", "terminal", "--hold", "-e", root.home + "/.local/bin/raccon", ...args]);
    root.closeRequested();
  }

  Process {
    running: true
    command: [root.home + "/.local/bin/raccon-sys", "info"]
    stdout: StdioCollector { onStreamFinished: { try { root.info = JSON.parse(text); } catch (e) { console.warn("About:", e); } } }
  }

  Text {
    visible: !root.info
    text: "Reading system information…"
    color: Theme.on_surface_variant; font { family: Theme.fontDisplay; pixelSize: 14 }
  }

  Repeater {
    model: root.rows
    InfoRow { required property var modelData; width: parent.width; label: modelData[0]; value: modelData[1] }
  }

  RowLayout {
    spacing: 10
    CutButton { text: "Diagnostics"; tone: "primary"; onClicked: root.terminal(["doctor"]) }
    // Preview only: applying an update overwrites local edits and belongs in a terminal.
    CutButton { text: "Preview update"; tone: "secondary"; onClicked: root.terminal(["update", "--dry-run"]) }
    CutButton {
      text: "Copy details"
      enabled: root.info !== null
      onClicked: Quickshell.execDetached(["wl-copy", "--", root.rows.map(r => r[0] + ": " + r[1]).join("\n")])
    }
  }
}
