import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
  id: root
  signal closeRequested
  property bool musicOpen: false
  // Fades the bar out while a full-screen picker shows the bare wallpaper.
  property bool hidden: false
  // Laptop panels at 1366 and handhelds at 1280 drop the meters; portrait tablets also drop the extras.
  readonly property bool compact: width < 1500
  readonly property bool narrow: width < 1000

  anchors { bottom: true; left: true; right: true }
  margins { left: 10; right: 10; bottom: 10 }
  implicitHeight: 64
  color: "transparent"
  exclusionMode: ExclusionMode.Normal
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.namespace: "raccon-bar"
  WlrLayershell.exclusiveZone: 64

  FontLoader {
    id: evaFont
    source: "fonts/Eva-Icons.ttf"
  }

  readonly property string iconFont: evaFont.name || "Eva-Icons"

  // The hard shadow sits a few pixels right of each pill, so the body stops short of the window edge.
  BarBody {
    anchors { fill: parent; rightMargin: Theme.shadowOffset + 2 }
    opacity: root.hidden ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.motionBase } }
    leftWing: leftSection.width + 28
    appsWidth: centerSection.width > 0 ? centerSection.width + 20 : 0
    rightWidth: rightSection.width + 28
  }

  // Three-region layout: fixed left, filling taskbar, implicit right
  RowLayout {
    id: barContent
    anchors { fill: parent; leftMargin: 14; rightMargin: 14 + Theme.shadowOffset + 2; topMargin: 15; bottomMargin: 5 }
    spacing: root.narrow ? 8 : 24
    opacity: root.hidden ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: Theme.motionBase } }

    BarWorkspaces {
      id: leftSection
      iconFont: root.iconFont
      count: root.narrow ? 5 : 9
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: implicitWidth
    }

    BarTaskbar {
      id: centerSection
      iconFont: root.iconFont
      Layout.preferredWidth: implicitWidth
      Layout.maximumWidth: Math.max(0, root.width - leftSection.width - rightSection.width - 120)
      Layout.alignment: Qt.AlignVCenter
      clip: true
    }

    Item {
      Layout.fillWidth: true
    }

    RowLayout {
      id: rightSection
      spacing: 3
      Layout.bottomMargin: 10
      Layout.alignment: Qt.AlignVCenter
      Layout.preferredWidth: implicitWidth

      RowLayout {
        visible: !root.narrow
        spacing: 3
        BarMusic { iconFont: root.iconFont; cardOpen: root.musicOpen }
        BarTray {}
      }
      BarPrivacy { iconFont: root.iconFont }
      BarHardware { iconFont: root.iconFont; visible: !root.compact }
      BarSystem { iconFont: root.iconFont; batteryOnly: root.narrow }
      BarNet { iconFont: root.iconFont; visible: !root.compact }
      BarStatus { iconFont: root.iconFont }
      BarNight { iconFont: root.iconFont; visible: !root.compact }
      BarTouch {}
      BarNotify { iconFont: root.iconFont }
      BarClock { iconFont: root.iconFont; narrow: root.narrow }
    }
  }
}
