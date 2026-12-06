pragma Singleton
import QtQuick
import Quickshell
import "BarOrder.js" as BarOrder

// The pieces at the status end of the bar, with the order and visibility the user chose.
Singleton {
  id: root

  readonly property var catalog: ({
    music: { label: "Music", icon: 0xf075a },
    tray: { label: "System tray", icon: 0xf003b },
    privacy: { label: "Privacy alerts", icon: 0xf0498 },
    hardware: { label: "Processor and memory", icon: 0xf035b },
    system: { label: "Volume and battery", icon: 0xf057e },
    net: { label: "Network speed", icon: 0xf04c5 },
    status: { label: "Connections", icon: 0xf05a9 },
    night: { label: "Night light", icon: 0xf0594 },
    touch: { label: "Touch controls", icon: 0xf0741 },
    notify: { label: "Notifications", icon: 0xf009a },
    clock: { label: "Clock", icon: 0xf0150 }
  })
  readonly property var defaults: Object.keys(catalog)
  readonly property var order: BarOrder.normalize(Theme.settings.bar_order, defaults)
  readonly property var hidden: BarOrder.known(Theme.settings.bar_hidden, defaults)
  readonly property var visibleOrder: order.filter(id => !hidden.includes(id))

  function glyph(id) { return String.fromCodePoint(catalog[id].icon); }
  function move(id, to) { Theme.setting("bar_order", BarOrder.move(order, id, to)); }
  function toggle(id) { Theme.setting("bar_hidden", BarOrder.toggle(hidden, id)); }
  function reset() {
    Theme.setting("bar_order", undefined);
    Theme.setting("bar_hidden", undefined);
  }
}
