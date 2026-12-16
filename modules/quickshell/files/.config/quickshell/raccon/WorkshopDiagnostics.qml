import QtQuick
import Quickshell
import Quickshell.Io

// On demand only: the doctor's checks and the running shell's own warnings, ready to paste in a report.
WorkshopCard {
  id: root
  title: "DIAGNOSTICS"

  property string report: ""

  Process {
    id: check
    command: ["sh", "-c", 'NO_COLOR=1 "$HOME/.local/bin/raccon" doctor 2>&1; printf "\nShell warnings\n"; qs -c raccon log --no-color 2>/dev/null | grep -E "WARN|ERROR" | tail -n 15']
    stdout: StdioCollector { onStreamFinished: root.report = text.trim() }
  }

  Row {
    spacing: 8
    CutButton { text: check.running ? "Checking…" : "Run checks"; tone: "secondary"; onClicked: check.running = true }
    CutButton {
      visible: root.report !== ""
      text: "Copy report"
      onClicked: Quickshell.execDetached(["wl-copy", "--", root.report])
    }
    CutButton {
      text: "Restart shell"
      onClicked: Quickshell.execDetached(["setsid", "-f", "sh", "-c", "qs -c raccon kill; sleep 1; qs -c raccon -d --no-duplicate"])
    }
  }
  Flickable {
    visible: root.report !== ""
    width: parent.width
    height: 220
    contentHeight: output.height
    clip: true
    Text {
      id: output
      width: parent.width
      wrapMode: Text.WrapAnywhere
      textFormat: Text.PlainText
      text: root.report
      color: Theme.on_surface
      font { family: Theme.fontMono; pixelSize: 11 }
    }
  }
}
