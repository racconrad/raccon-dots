import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Appears only while something is live: an app recording the microphone or camera, or a VPN connection.
Grid {
  id: root
  property string iconFont: "Eva-Icons"
  columns: Theme.barVertical ? 1 : 32
  spacing: 5

  readonly property var nodes: Pipewire.nodes.values
  // Properties are only filled in for tracked nodes.
  PwObjectTracker { objects: root.nodes }

  function streams(mediaClass) {
    return nodes.some(n => n.isStream && n.properties["media.class"] === mediaClass
      // Level meters and visualizers capture the sink's monitor, not a microphone.
      && n.properties["stream.capture.sink"] !== "true");
  }
  readonly property bool micLive: streams("Stream/Input/Audio")
  readonly property bool cameraLive: streams("Stream/Input/Video")
  property bool vpnUp: false

  Process {
    id: vpnProc
    command: ["nmcli", "-t", "-f", "TYPE", "connection", "show", "--active"]
    stdout: StdioCollector {
      onStreamFinished: root.vpnUp = String(text).split("\n").some(t => t === "vpn" || t === "wireguard" || t === "tun")
    }
  }
  Timer { interval: 20000; running: true; repeat: true; triggeredOnStart: true; onTriggered: if (!vpnProc.running) vpnProc.running = true }

  component Dot: Paper {
    id: dot
    property string glyph
    property var tone: Theme.tone("error")
    property string tip
    width: 30; height: 30
    implicitWidth: width; implicitHeight: height
    fill: tone.bg
    ink: Theme.ink
    shadowColor: tone.shadow
    border: Theme.border
    shadowOffset: 4
    radius: height / 2
    bare: false
    tilt: 0
    Text {
      anchors.centerIn: parent
      text: dot.glyph
      font.family: root.iconFont
      font.pixelSize: 15
      color: dot.tone.fg
    }
    HoverHandler { id: hh }
    Text {
      // A side bar is too thin for the label.
      visible: hh.hovered && !Theme.barVertical
      anchors { bottom: parent.top; horizontalCenter: parent.horizontalCenter; bottomMargin: 6 }
      text: dot.tip
      font.family: Theme.fontMono
      font.pixelSize: 11
      color: Theme.on_surface
    }
  }

  Dot { visible: root.micLive;    glyph: ""; tip: "Microphone in use" }
  Dot { visible: root.cameraLive; glyph: ""; tip: "Camera in use" }
  Dot { visible: root.vpnUp;      glyph: ""; tone: Theme.tone("primary"); tip: "VPN connected" }
}
