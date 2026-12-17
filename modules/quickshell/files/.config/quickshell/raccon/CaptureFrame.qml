import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Recording controls. Area recordings get a frame just outside the region and a control pill placed
// outside it too, so neither appears in the video. Full-screen recordings show nothing at all
// (anything drawn would be recorded); use the shortcuts instead.
// Opened and closed by raccon-rec; it polls the status once a second only while it exists.
PanelWindow {
  id: root
  signal closeRequested

  readonly property string bin: Quickshell.env("HOME") + "/.local/bin/raccon-capture"
  property int seconds: 0
  property bool paused: false
  property string audio: "none"
  property real gx: 0
  property real gy: 0
  property real gw: 0
  property real gh: 0
  readonly property real gap: 6

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-capture-frame"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: pill }

  Process {
    id: statusProc
    command: [root.bin, "status"]
    running: true
    stdout: SplitParser {
      onRead: line => {
        const parts = line.split(" ");
        if (parts[0] !== "recording" && parts[0] !== "paused") return;
        root.paused = parts[0] === "paused";
        root.seconds = parseInt(parts[1]) || 0;
        root.audio = parts[2] || "none";
        if (parts.length < 5) { root.gw = 0; return; }
        const pos = parts[3].split(",");
        const size = parts[4].split("x");
        root.gx = parseFloat(pos[0]); root.gy = parseFloat(pos[1]);
        root.gw = parseFloat(size[0]); root.gh = parseFloat(size[1]);
      }
    }
  }
  Timer { interval: 1000; running: true; repeat: true; onTriggered: statusProc.running = true }

  Rectangle {
    visible: root.gw > 0
    x: root.gx - root.gap; y: root.gy - root.gap
    width: root.gw + root.gap * 2; height: root.gh + root.gap * 2
    radius: 12
    color: "transparent"
    border.width: 3
    border.color: Theme.tertiary
  }

  // Below the region when it fits, otherwise above; hidden when the region leaves no room.
  readonly property real pillY: gy + gh + gap + 10 + pill.height <= height ? gy + gh + gap + 10
    : (gy - gap - 10 - pill.height >= 0 ? gy - gap - 10 - pill.height : -1)

  Rectangle {
    id: pill
    visible: root.gw > 0 && root.pillY >= 0
    height: 30; width: controls.implicitWidth + 24; radius: 15
    x: Math.max(8, Math.min(root.width - width - 8, root.gx + root.gw / 2 - width / 2))
    y: root.pillY
    color: Theme.tone("primary").bg

    Row {
      id: controls
      anchors.centerIn: parent
      spacing: 10

      Rectangle {
        width: 8; height: 8; radius: 4; anchors.verticalCenter: parent.verticalCenter
        color: root.paused ? "transparent" : Theme.error
        border { width: root.paused ? 2 : 0; color: Theme.error }
      }
      Text {
        anchors.verticalCenter: parent.verticalCenter
        text: String(Math.floor(root.seconds / 60)).padStart(2, "0") + ":" + String(root.seconds % 60).padStart(2, "0")
          + "  " + Math.round(root.gw) + "×" + Math.round(root.gh)
        color: Theme.tone("primary").fg
        font { family: Theme.fontDisplay; pixelSize: 11; weight: Font.Bold }
      }
      Text {
        visible: root.audio !== "none"
        anchors.verticalCenter: parent.verticalCenter
        text: root.audio === "mic" ? "󰍬" : "󰓃"
        color: Theme.tone("primary").fg
        font { family: Theme.fontMono; pixelSize: 13 }
      }
      Repeater {
        model: [
          { glyph: root.paused ? "\uf04b" : "\uf04c", args: ["pause-toggle"] },
          { glyph: "\uf04d", args: ["stop"] }
        ]
        Item {
          required property var modelData
          width: 22; height: 22; anchors.verticalCenter: parent.verticalCenter
          Text { anchors.centerIn: parent; text: parent.modelData.glyph; color: Theme.tone("primary").fg; font { family: Theme.fontMono; pixelSize: 13 } }
          MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached([root.bin, "rec", ...parent.modelData.args])
          }
        }
      }
    }
  }
}
