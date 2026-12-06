import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "AlertRules.js" as Rules

// Opt-in warnings. Each level is announced once, until the value recovers.
Scope {
  id: root

  readonly property var power: UPower.displayDevice
  readonly property int percent: power && power.isPresent ? Math.round(power.percentage * 100) : 100
  readonly property int batteryStage: Prefs.alertBattery
    ? Rules.battery(percent, !!power && power.state === UPowerDeviceState.Discharging) : 0
  property int toldBattery: 0
  property int toldDisk: 0

  function warn(stage, title, body) {
    Quickshell.execDetached(["notify-send", "-a", "Raccon", "-u", stage > 1 ? "critical" : "normal", title, body]);
  }

  onBatteryStageChanged: {
    if (batteryStage > toldBattery) warn(batteryStage, "Battery low", percent + "% left. Plug in soon.");
    toldBattery = batteryStage;
  }

  Process {
    id: usage
    command: ["df", "-P", "/"]
    stdout: StdioCollector {
      onStreamFinished: {
        const used = parseInt((text.trim().split("\n").pop().split(/\s+/)[4]) ?? "");
        if (isNaN(used)) return;
        const stage = Rules.disk(used);
        if (stage > root.toldDisk) root.warn(stage, "Disk almost full", "The system disk is " + used + "% used.");
        root.toldDisk = stage;
      }
    }
  }
  Timer { interval: 600000; repeat: true; triggeredOnStart: true; running: Prefs.alertDisk; onTriggered: usage.running = true }
}
