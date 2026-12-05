import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "AsciiFrame.js" as Ascii

// Animated ASCII backdrop above the wallpaper and below every window.
Scope {
  id: root

  property string powerMode: "complete"
  property var levels: []
  property int tick: 0
  readonly property bool enabled: Theme.settings.ascii_wallpaper === true
  // Working and power-saving modes promise no continuous effects.
  readonly property bool running: enabled && powerMode !== "working" && powerMode !== "performance"
  readonly property string folder: Quickshell.env("HOME") + "/.config/quickshell/raccon/"

  FileView {
    path: Quickshell.env("HOME") + "/.local/state/desktop-power/status.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: { try { root.powerMode = JSON.parse(text()).mode ?? "complete"; } catch (e) {} }
  }
  FileView { id: art; path: root.folder + "raccoon.txt" }

  Process {
    running: root.running
    command: ["cava", "-p", root.folder + "ascii-cava.conf"]
    stdout: SplitParser { onRead: line => root.levels = line.split(";").filter(v => v !== "").map(v => v / 100) }
    onRunningChanged: if (!running) root.levels = []
  }
  Timer { interval: root.powerMode === "balanced" ? 160 : 90; running: root.running; repeat: true; onTriggered: root.tick++ }

  Variants {
    model: root.running ? Quickshell.screens : []
    PanelWindow {
      id: window
      required property var modelData
      screen: modelData
      anchors { top: true; bottom: true; left: true; right: true }
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      mask: Region {}
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.namespace: "raccon-ascii"

      FontMetrics { id: cell; font: field.font }
      Text {
        id: field
        anchors.fill: parent
        textFormat: Text.PlainText
        color: Qt.alpha(Theme.primary, 0.5)
        font { family: Theme.fontMono; pixelSize: 16 }
        text: Ascii.frame(Math.floor(window.width / Math.max(1, cell.averageCharacterWidth)),
          Math.floor(window.height / Math.max(1, cell.height)), root.tick, root.levels)
      }
      Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: Math.round(Math.sin(root.tick / 12) * 8)
        text: art.text()
        textFormat: Text.PlainText
        color: Qt.alpha(Theme.on_surface, 0.55)
        font { family: Theme.fontMono; pixelSize: 20 }
      }
    }
  }
}
