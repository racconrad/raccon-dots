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

  // Material battery glyphs in tenths: empty outline, 10% to 90%, full.
  readonly property var drain: [0xf008e, 0xf007a, 0xf007b, 0xf007c, 0xf007d, 0xf007e, 0xf007f, 0xf0080, 0xf0081, 0xf0082, 0xf0079]
  readonly property var fill_: [0xf089f, 0xf089c, 0xf0086, 0xf0087, 0xf0088, 0xf089d, 0xf0089, 0xf089e, 0xf008a, 0xf008b, 0xf0085]
  readonly property string glyph: String.fromCodePoint((charging ? fill_ : drain)[Math.max(0, Math.min(10, Math.round(percent / 10)))])
  readonly property string stateText: !hasBattery ? "" : full ? "Fully charged" : charging ? "Charging" + (remaining ? ", " + remaining + " to full" : "") : "On battery" + (remaining ? ", " + remaining + " left" : "")

  visible: hasBattery
  width: !visible ? 0 : (Theme.barVertical ? 36 : content.width + 16)
  height: Theme.barVertical ? content.height + 12 : 30
  implicitWidth: width
  implicitHeight: height
  Behavior on width { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase; easing.type: Easing.OutCubic } }
  tip: percent + "%\n" + stateText + "\nClick for power modes"
  fill: errorColors.bg
  ink: Theme.ink
  shadowColor: "transparent"
  border: Theme.border
  shadowOffset: 4
  radius: Math.min(width, height) / 2
  bare: !low
  tilt: 0

  Grid {
    id: content
    anchors.centerIn: parent
    columns: Theme.barVertical ? 1 : 32
    spacing: 3
    horizontalItemAlignment: Grid.AlignHCenter
    verticalItemAlignment: Grid.AlignVCenter

    Text {
      text: root.glyph
      font { family: Theme.fontMono; pixelSize: 18 }
      color: root.levelColor
    }
    Text {
      visible: Prefs.option("battery_percent")
      text: root.percent + "%"
      font { family: Theme.fontMono; pixelSize: 12; weight: Font.DemiBold }
      color: root.low ? root.errorColors.fg : root.paperColors.fg
    }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "raccon", "openMenu", "2"])
  }
}
