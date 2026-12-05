import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// On-screen level indicator, fed by raccon-osd over IPC.
PanelWindow {
  id: root

  property string kind: "volume"
  property int percent: 0
  property bool muted: false
  readonly property string glyph: kind === "brightness" ? "󰃠"
    : kind === "mic" ? (muted ? "󰍭" : "󰍬") : (muted ? "󰖁" : "󰕾")

  function show(nextKind, nextPercent, nextMuted) {
    root.kind = nextKind;
    root.percent = nextPercent;
    root.muted = nextMuted;
    root.screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
    hideTimer.restart();
  }

  visible: hideTimer.running
  anchors { bottom: true }
  margins { bottom: 96 }
  implicitWidth: 300
  implicitHeight: 56
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  mask: Region {}
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-osd"

  Timer { id: hideTimer; interval: 1400 }

  Panel { width: parent.width - Theme.shadowOffset; height: parent.height - Theme.shadowOffset }

  RowLayout {
    anchors { fill: parent; leftMargin: 18; rightMargin: 18 + Theme.shadowOffset; bottomMargin: Theme.shadowOffset }
    spacing: 12
    Text { text: root.glyph; color: Theme.on_surface; font { family: Theme.fontMono; pixelSize: 20 } }
    Rectangle {
      Layout.fillWidth: true; Layout.preferredHeight: 10
      radius: 5; color: Theme.surface_container_highest
      Rectangle {
        width: parent.width * Math.min(1, root.percent / 100); height: parent.height; radius: 5
        color: root.muted ? Theme.outline : Theme.primary
        Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }
      }
    }
    Text {
      Layout.preferredWidth: 46; horizontalAlignment: Text.AlignRight
      text: root.muted ? "Off" : root.percent + "%"
      color: Theme.on_surface; font { family: Theme.fontMono; pixelSize: 13 }
    }
  }
}
