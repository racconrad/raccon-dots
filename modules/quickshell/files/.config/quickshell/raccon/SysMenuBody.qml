import QtQuick
import Quickshell

// Processor history, three gauges, the busiest processes and the way to the full panel.
Column {
  id: root

  property var stats: null
  property bool filled: false
  signal leaving

  spacing: 14

  Item {
    width: parent.width; height: 30
    Text {
      anchors.bottom: parent.bottom
      text: "Processor"
      color: Theme.on_surface_variant; font { family: Theme.fontDisplay; pixelSize: 14; weight: Font.Bold }
    }
    Text {
      anchors { right: parent.right; bottom: parent.bottom; bottomMargin: -3 }
      text: SysStats.cpu + "%"
      color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 30; weight: Font.Black }
    }
  }

  SysSpark { width: parent.width; height: 56; count: 30; gap: 3; values: root.filled ? SysStats.history : [] }

  Row {
    width: parent.width
    Repeater {
      model: 3

      Column {
        id: gauge
        required property int index
        width: root.width / 3
        spacing: 4
        readonly property var entry: [SysStats.mem, SysStats.diskRoot, SysStats.temp][index]

        SysRing {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 72; height: 72
          fraction: root.filled ? gauge.entry / 100 : 0
          accent: [Theme.tertiary, Theme.secondary, Theme.primary][gauge.index]
          Text {
            anchors.centerIn: parent
            text: gauge.entry + (gauge.index === 2 ? "°" : "%")
            color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 17; weight: Font.Black }
          }
        }
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: ["Memory", "Disk", "Heat"][gauge.index]
          color: Theme.on_surface_variant; font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.Medium }
        }
      }
    }
  }

  Column {
    width: parent.width
    spacing: 5
    Repeater {
      model: 4

      Rectangle {
        required property int index
        readonly property var process: root.stats?.processes?.[index] ?? null
        width: root.width; height: 24; radius: 12; antialiasing: true
        color: Theme.surface_container_highest

        Rectangle {
          width: Math.max(height, parent.width * Math.min(100, process?.cpu ?? 0) / 100)
          height: parent.height; radius: parent.radius; antialiasing: true
          color: Qt.alpha(Theme.primary, 0.32)
          visible: process !== null
          Behavior on width { enabled: Theme.animations; NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        }
        Text {
          anchors { left: parent.left; leftMargin: 12; right: load.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
          text: process?.name ?? ""; elide: Text.ElideRight
          color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 13; weight: Font.DemiBold }
        }
        Text {
          id: load
          anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
          text: process ? process.cpu + "%" : ""
          color: Theme.on_surface_variant; font { family: Theme.fontMono; pixelSize: 12 }
        }
      }
    }
  }

  CutButton {
    width: parent.width; height: 34
    text: "Open system panel"; tone: "primary"
    onClicked: { root.leaving(); Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "extras", "open", "system"]); }
  }
}
