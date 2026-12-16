import QtQuick

Column {
  id: root
  spacing: 6

  function glyph(codepoint) { return String.fromCodePoint(codepoint); }

  ConfigRow {
    width: root.width; label: "On-screen keypad"; icon: root.glyph(0xf030c); on: Prefs.lockKeypad
    state_: "A button to type the password without a keyboard"
    onTriggered: Theme.setting("lock_keypad", !Prefs.lockKeypad)
    ConfigSwitch { on: Prefs.lockKeypad }
  }
  ConfigRow {
    width: root.width; label: "Shut down button"; icon: root.glyph(0xf0425); on: Prefs.lockPower
    state_: "Anyone at the locked screen can power the machine off"
    onTriggered: Theme.setting("lock_power", !Prefs.lockPower)
    ConfigSwitch { on: Prefs.lockPower }
  }
  ConfigRow {
    width: root.width; label: "Moving background"; icon: root.glyph(0xf0e09); on: Prefs.lockMotion
    state_: "Keeps videos and scenes playing while locked"
    onTriggered: Theme.setting("lock_motion", !Prefs.lockMotion)
    ConfigSwitch { on: Prefs.lockMotion }
  }
  ConfigRow {
    width: root.width; label: "Clock and date"; icon: root.glyph(0xf0150); on: Prefs.lockClock
    state_: "Time and date above the password block"
    onTriggered: Theme.setting("lock_clock", !Prefs.lockClock)
    ConfigSwitch { on: Prefs.lockClock }
  }
}
