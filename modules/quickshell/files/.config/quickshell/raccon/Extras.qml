import QtQuick
import Quickshell
import Quickshell.Io

// Notifications, indicators and utility screens:
//   qs -c raccon ipc call extras toggle about
Scope {
  id: root

  LazyLoader { id: about; About { onCloseRequested: about.active = false } }
  LazyLoader { id: system; SysPanel { onCloseRequested: system.active = false } }
  property string noteDraft: ""
  LazyLoader { id: note; QuickNote { draft: root.noteDraft; onDraftEdited: text => root.noteDraft = text; onCloseRequested: note.active = false } }
  Alerts {}
  // The night light schedule runs whether or not its bar piece is shown.
  Component.onCompleted: NightState.refresh()
  LazyLoader { id: workshop; Workshop { onCloseRequested: workshop.active = false } }
  LazyLoader { id: lyrics; Lyrics { onCloseRequested: lyrics.active = false } }
  LazyLoader { active: Notify.centerOpen; NotifyCenter {} }
  NotifyPopups {}
  Osd { id: indicator }
  AsciiWallpaper {}
  LiveBackground {}

  readonly property var screens: ({ about, system, lyrics, workshop, note })

  function show(name) {
    const target = root.screens[name];
    if (target) target.active = true;
  }

  IpcHandler {
    target: "extras"

    function toggle(name: string): void {
      const target = root.screens[name];
      if (target) target.active = !target.active;
    }
    function open(name: string): void { root.show(name); }
    function notifications(): void { Notify.toggleCenter(); }
    function dnd(): void { Notify.toggleDnd(); }
    function focus(): void { Focus.toggle(); }
    function clearNotifications(): void { Notify.clear(); }
    function ascii(): void { Theme.setting("live_background", Theme.liveScene === "ascii" ? "" : "ascii"); }
    function osd(kind: string, percent: int, muted: bool): void { indicator.show(kind, percent, muted); }
    function mode(name: string): void { indicator.showMode(name); }
  }
}
