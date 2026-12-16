import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Appears only while an app is recording the microphone or camera.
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

  component Dot: Paper {
    id: dot
    property string glyph
    property var tone: Theme.tone("error")
    width: 30; height: 30
    implicitWidth: width; implicitHeight: height
    fill: tone.bg
    ink: Theme.ink
    shadowColor: "transparent"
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
  }

  Dot { visible: root.micLive;    glyph: ""; tip: "Microphone in use" }
  Dot { visible: root.cameraLive; glyph: ""; tip: "Camera in use" }
}
