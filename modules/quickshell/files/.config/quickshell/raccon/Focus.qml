pragma Singleton
import QtQuick
import Quickshell

// Focus mode: popups quiet, bar away and a countdown running. Saved, so a shell restart keeps it.
Singleton {
  id: root

  readonly property real until: typeof Theme.settings.focus_until === "number" ? Theme.settings.focus_until : 0
  readonly property bool active: until > 0

  function countdown(args) { Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/countdown", ...args]); }
  function toggle() { active ? stop() : start(); }
  function start() {
    Theme.setting("focus_until", Date.now() + Prefs.focusMinutes * 60000);
    countdown(["start", Prefs.focusMinutes + "m", "Focus"]);
  }
  function stop() {
    Theme.setting("focus_until", undefined);
    countdown(["stop"]);
  }

  Timer {
    interval: 2000; repeat: true; triggeredOnStart: true
    running: root.active
    // The countdown announces the end itself.
    onTriggered: if (Date.now() >= root.until) Theme.setting("focus_until", undefined)
  }
}
