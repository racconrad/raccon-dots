import QtQuick
import Quickshell
import Quickshell.Services.UPower

Paper {
  id: root
  property string iconFont: "Eva-Icons"

  readonly property var battery: UPower.displayDevice
  readonly property bool hasBattery: Boolean(battery && battery.isPresent)
  readonly property int percent: hasBattery ? Math.round(battery.percentage * 100) : 0
  readonly property bool charging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)
  readonly property bool low: hasBattery && !charging && percent <= 20
  readonly property var paperColors: Theme.tone("paper")
  readonly property var errorColors: Theme.tone("error")

  visible: hasBattery
  width: visible ? content.width + 20 : 0
  height: 30
  implicitWidth: width
  implicitHeight: height
  fill: errorColors.bg
  ink: Theme.ink
  shadowColor: Theme.error
  border: Theme.border
  shadowOffset: 4
  radius: height / 2
  bare: !low
  tilt: 0

  Row {
    id: content
    anchors.centerIn: parent
    spacing: 4
    Text {
      text: root.charging ? "\uead3" : "\uea3f"
      font.family: root.iconFont
      font.pixelSize: 15
      color: root.low ? root.errorColors.fg : (root.charging ? Theme.primary : root.paperColors.fg)
      anchors.verticalCenter: parent.verticalCenter
    }
    Text {
      text: root.percent + "%"
      font.family: Theme.fontMono
      font.pixelSize: 12
      color: root.low ? root.errorColors.fg : root.paperColors.fg
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "openMenu", "2"])
  }
}
