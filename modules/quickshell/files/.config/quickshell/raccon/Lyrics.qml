import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Wayland

// Synced lyrics of the playing track. Opening it sends the track to lrclib.net.
PanelWindow {
  id: root
  signal closeRequested

  readonly property var player: {
    const all = Mpris.players.values;
    return all.find(p => p.isPlaying) ?? all[0] ?? null;
  }
  readonly property string track: player ? player.trackArtist + " - " + player.trackTitle : ""
  property var song: null
  property int current: -1

  function refresh() {
    root.song = null;
    root.current = -1;
    fetch.running = false;
    fetch.running = true;
  }
  onTrackChanged: settle.restart()

  anchors { top: true; right: true }
  margins { top: 10; right: 10 }
  implicitWidth: 440
  implicitHeight: 380
  color: "transparent"
  exclusionMode: ExclusionMode.Normal
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "raccon-lyrics"

  Timer { id: settle; interval: 500; running: true; onTriggered: root.refresh() }
  Process {
    id: fetch
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-lyrics"]
    stdout: StdioCollector { onStreamFinished: { try { root.song = JSON.parse(text); } catch (e) {} } }
  }
  Timer {
    interval: 400; repeat: true
    running: Boolean(root.player?.isPlaying && root.song?.lines?.length)
    onTriggered: {
      root.player.positionChanged();
      let next = -1;
      while (next + 1 < root.song.lines.length && root.song.lines[next + 1][0] <= root.player.position) next++;
      root.current = next;
    }
  }

  Panel { width: parent.width - Theme.shadowOffset; height: parent.height - Theme.shadowOffset }

  Text {
    anchors { left: parent.left; right: close.left; top: parent.top; margins: 16 }
    text: root.song?.title ? root.song.artist + " - " + root.song.title : "Lyrics"
    textFormat: Text.PlainText; elide: Text.ElideRight
    color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 16; weight: 800 }
  }
  CutButton {
    id: close
    anchors { right: parent.right; top: parent.top; margins: 12 }
    icon: "󰅖"; Accessible.name: "Close lyrics"
    onClicked: root.closeRequested()
  }

  ListView {
    id: lines
    visible: Boolean(root.song?.lines?.length)
    anchors { fill: parent; margins: 16; topMargin: 56; rightMargin: 22; bottomMargin: 22 }
    clip: true; spacing: 8
    model: root.song?.lines ?? []
    currentIndex: root.current
    preferredHighlightBegin: height / 2 - 20; preferredHighlightEnd: height / 2 + 20
    highlightRangeMode: ListView.ApplyRange
    delegate: Text {
      required property var modelData
      required property int index
      width: lines.width; wrapMode: Text.Wrap; textFormat: Text.PlainText
      text: modelData[1] || "♪"
      color: index === root.current ? Theme.primary : Theme.on_surface_variant
      font { family: Theme.fontDisplay; pixelSize: index === root.current ? 18 : 14; weight: index === root.current ? 800 : 400 }
    }
  }

  Flickable {
    visible: !lines.visible
    anchors { fill: parent; margins: 16; topMargin: 56; rightMargin: 22; bottomMargin: 22 }
    clip: true; contentHeight: plain.implicitHeight
    Text {
      id: plain
      width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText
      text: !root.song ? "Searching…" : (root.song.plain || root.song.error || "No lyrics found")
      color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14 }
    }
  }
}
