import QtQuick
import Quickshell
import Quickshell.Services.UPower

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  readonly property var battery: UPower.displayDevice
  readonly property bool hasBattery: Boolean(battery && battery.isPresent)
  readonly property int percent: hasBattery ? Math.round(battery.percentage * 100) : 0
  readonly property bool full: hasBattery && battery.state === UPowerDeviceState.FullyCharged
  readonly property bool charging: hasBattery && battery.state === UPowerDeviceState.Charging
  readonly property bool discharging: hasBattery && battery.state === UPowerDeviceState.Discharging
  readonly property bool low: discharging && percent <= 20
  readonly property var paperColors: Theme.tone("paper")
  readonly property var errorColors: Theme.tone("error")
  readonly property color levelColor: low ? errorColors.fg : (charging || full ? Theme.primary : paperColors.fg)
  // UPower reports seconds, 0 while it has no estimate.
  readonly property real seconds: !hasBattery ? 0 : (charging ? battery.timeToFull : (discharging ? battery.timeToEmpty : 0))
  readonly property string remaining: {
    if (seconds <= 0) return "";
    const m = Math.round(seconds / 60);
    return (m >= 60 ? Math.floor(m / 60) + "h " : "") + (m % 60) + "m";
  }

  visible: hasBattery
  width: !visible ? 0 : (Theme.barVertical ? 36 : content.width + 20)
  height: Theme.barVertical ? content.height + 12 : 30
  implicitWidth: width
  implicitHeight: height
  Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }
  fill: errorColors.bg
  ink: Theme.ink
  shadowColor: Theme.error
  border: Theme.border
  shadowOffset: 4
  radius: Math.min(width, height) / 2
  bare: !low
  tilt: 0

  HoverHandler { id: hh }

  Grid {
    id: content
    anchors.centerIn: parent
    columns: Theme.barVertical ? 1 : 32
    spacing: 5
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    // Cell that fills with the charge; the bolt shows while charging, the arrow while draining.
    Item {
      width: 22; height: 12

      Rectangle {
        width: 20; height: parent.height; radius: 3
        color: "transparent"; border.width: 1.5; border.color: root.levelColor
        Rectangle {
          x: 2; y: 2; height: parent.height - 4; radius: 1.5
          width: Math.max(2, (parent.width - 4) * root.percent / 100)
          color: root.levelColor
          Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase } }
        }
      }
      Rectangle { x: 20; y: 4; width: 2; height: 4; radius: 1; color: root.levelColor }

      Text {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -1
        visible: root.charging
        text: ""
        font.family: root.iconFont
        font.pixelSize: 12
        color: root.paperColors.bg
        style: Text.Outline
        styleColor: root.levelColor

        SequentialAnimation on opacity {
          running: root.charging && Theme.animations && root.visible
          loops: Animation.Infinite
          NumberAnimation { to: 0.35; duration: 900; easing.type: Easing.InOutSine }
          NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
        }
      }
    }

    Text {
      text: root.percent + "%"
      font.family: Theme.fontMono
      font.pixelSize: 12
      color: root.low ? root.errorColors.fg : root.paperColors.fg
    }

    // Charging shows the time to full, draining the time left; only on hover so the bar stays compact.
    Text {
      visible: hh.hovered && root.remaining !== "" && !Theme.barVertical
      text: (root.charging ? "↑ " : "↓ ") + root.remaining
      font.family: Theme.fontMono
      font.pixelSize: 11
      color: root.low ? root.errorColors.fg : root.paperColors.fg
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "openMenu", "2"])
  }
}
