pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The desktop notification server: popups on arrival, history until dismissed.
Singleton {
  id: root

  readonly property bool dnd: Theme.settings.dnd === true
  readonly property int popupSeconds: Theme.settings.popup_seconds > 0 ? Theme.settings.popup_seconds : 1
  readonly property int historyLimit: 60
  readonly property int count: server.trackedNotifications.values.length
  property var popups: []
  property bool centerOpen: false
  signal arrived

  // Newest first, one group per application.
  readonly property var groups: {
    const byApp = new Map();
    for (const n of [...server.trackedNotifications.values].reverse()) {
      const app = n.appName || "Other";
      if (!byApp.has(app)) byApp.set(app, []);
      byApp.get(app).push(n);
    }
    return [...byApp].map(([app, items]) => ({ app, items }));
  }

  function hide(n) {
    root.popups = root.popups.filter(p => p !== n);
    if (n && n.transient) n.expire();
  }
  function clear(items) {
    for (const n of (items ?? [...server.trackedNotifications.values])) n.dismiss();
  }
  function toggleDnd() { Theme.setting("dnd", !root.dnd); if (root.dnd) root.popups = []; }
  function toggleCenter() { root.centerOpen = !root.centerOpen; if (root.centerOpen) root.popups = []; }

  NotificationServer {
    id: server
    keepOnReload: true
    bodySupported: true
    actionsSupported: true
    imageSupported: true
    persistenceSupported: true
    onNotification: n => {
      n.tracked = true;
      n.closed.connect(() => root.popups = root.popups.filter(p => p !== n));
      root.arrived();
      const quiet = root.centerOpen || (root.dnd && n.urgency !== NotificationUrgency.Critical);
      if (!quiet) root.popups = [n, ...root.popups].slice(0, 4);
      else if (n.transient) n.expire();
      const all = server.trackedNotifications.values;
      if (all.length > root.historyLimit) all[0].expire();
    }
  }
}
