pragma Singleton
import QtQuick
import QtQml
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The desktop notification server: popups on arrival, history until dismissed.
Singleton {
  id: root

  readonly property bool dnd: Theme.settings.dnd === true || Focus.active
  readonly property int popupSeconds: Theme.settings.popup_seconds > 0 ? Theme.settings.popup_seconds : 1
  readonly property int historyLimit: 60
  // Someone who picked another daemon keeps it: the shell then leaves the D-Bus name alone.
  readonly property string daemon: pick(override.text(), "notifications") ?? pick(receipt.text(), "choices")?.notifications ?? ""
  readonly property bool external: daemon === "swaync" || daemon === "mako"
  readonly property var tracked: host.object?.trackedNotifications.values ?? []
  readonly property int count: tracked.length
  property var popups: []
  // Repeat counts by notification id, and the last arrival per app+summary+body.
  property var repeats: ({})
  property var recent: ({})
  property bool centerOpen: false
  signal arrived

  // Newest first, one group per application.
  readonly property var groups: {
    const byApp = new Map();
    for (const n of [...root.tracked].reverse()) {
      const app = n.appName || "Other";
      if (!byApp.has(app)) byApp.set(app, []);
      byApp.get(app).push(n);
    }
    return [...byApp].map(([app, items]) => ({ app, items }));
  }

  function pick(text, key) {
    try { return JSON.parse(text)[key]; } catch (_) { return undefined; }
  }
  function hide(n) {
    root.popups = root.popups.filter(p => p !== n);
    if (n && n.transient) n.expire();
  }
  function clear(items) {
    for (const n of (items ?? [...root.tracked])) n.dismiss();
  }
  function toggleDnd() {
    Theme.setting("dnd", Theme.settings.dnd !== true);
    if (root.dnd) root.popups = [];
    Quickshell.execDetached(["qs", "-c", "raccon", "ipc", "call", "extras", "mode", root.dnd ? "dnd-on" : "dnd-off"]);
  }
  function toggleCenter() { root.centerOpen = !root.centerOpen; if (root.centerOpen) root.popups = []; }

  FileView { id: receipt; path: Quickshell.env("HOME") + "/.rdot"; blockLoading: true; printErrors: false }
  FileView { id: override; path: Quickshell.env("HOME") + "/.config/raccon/apps.json"; blockLoading: true; printErrors: false }

  Instantiator {
    id: host
    active: !root.external
    delegate: NotificationServer {
      keepOnReload: true
      bodySupported: true
      actionsSupported: true
      imageSupported: true
      persistenceSupported: true
      onNotification: n => {
        // The bar indicator already shows canvas state.
        if (/canvas/i.test((n.appName || "") + " " + (n.summary || ""))) { n.expire(); return; }
        const key = [n.appName, n.summary, n.body].join("\u0000");
        const prev = root.recent[key];
        if (prev && Date.now() - prev.t < 5000 && root.tracked.includes(prev.n)) {
          root.repeats = Object.assign({}, root.repeats, { [prev.n.id]: (root.repeats[prev.n.id] ?? 1) + 1 });
          prev.t = Date.now();
          n.expire();
          return;
        }
        root.recent[key] = { n, t: Date.now() };
        n.tracked = true;
        n.closed.connect(() => root.popups = root.popups.filter(p => p !== n));
        root.arrived();
        const quiet = root.centerOpen || (root.dnd && n.urgency !== NotificationUrgency.Critical);
        if (!quiet) root.popups = [n, ...root.popups].slice(0, 4);
        else if (n.transient) n.expire();
        const all = root.tracked;
        if (all.length > root.historyLimit) all[0].expire();
      }
    }
  }
}
