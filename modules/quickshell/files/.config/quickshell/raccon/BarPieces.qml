pragma Singleton
import QtQuick
import Quickshell
import "BarOrder.js" as BarOrder

// The pieces at the status end of the bar, with the order and visibility the user chose.
Singleton {
  id: root

  readonly property var builtin: ({
    hardware: { label: "Processor and memory", detail: "Load of both; click for the system panel", icon: 0xf035b },
    tray: { label: "System tray", detail: "Icons of apps running in the background", icon: 0xf003b },
    privacy: { label: "Privacy alerts", detail: "Warns while the mic or camera is in use", icon: 0xf0498 },
    canvas: { label: "Canvas switch", detail: "Appears for a moment when the mode changes", icon: 0xf06e4 },
    status: { label: "Volume and Bluetooth", detail: "Scroll for volume; Bluetooth when connected", icon: 0xf057e },
    system: { label: "Battery and updates", detail: "Charge level and pending updates", icon: 0xf0079 },
    net: { label: "Network and VPN", detail: "A dot marks the VPN; speeds on hover", icon: 0xf05a9 },
    notify: { label: "Notifications", detail: "Unread count; right-click to silence", icon: 0xf009a },
    clock: { label: "Clock and power", detail: "Time, calendar, display and power buttons", icon: 0xf0150 },
    music: { label: "Music", detail: "Playback controls while something plays", icon: 0xf075a },
    awake: { label: "Keep awake", detail: "Stops the screen from sleeping", icon: 0xf06ca },
    night: { label: "Night light", detail: "Warmer colours; scroll to adjust", icon: 0xf0594 },
    touch: { label: "Touch controls", detail: "Keyboard and rotation on touch screens", icon: 0xf0741 }
  })
  // Parts of pieces that can be switched off one by one.
  readonly property var details: [
    { key: "bar_launcher", label: "Launcher button" },
    { key: "hardware_graph", label: "Processor graph" },
    { key: "hardware_percent", label: "Processor percentage" },
    { key: "hardware_memory", label: "Memory ring" },
    { key: "volume_percent", label: "Volume percentage" },
    { key: "bluetooth_icon", label: "Bluetooth icon" },
    { key: "battery_percent", label: "Battery percentage" },
    { key: "clock_display_button", label: "Display options button" },
    { key: "clock_power_button", label: "Session button" }
  ]
  // The user's widgets sit before the notifications.
  readonly property var catalog: {
    const all = {};
    for (const id in builtin) {
      if (id === "notify")
        for (const own of UserWidgets.ids)
          all[own] = { label: UserWidgets.defs[own].label || own.slice(7), detail: "Your widget", icon: 0xf0431 };
      all[id] = builtin[id];
    }
    return all;
  }
  readonly property var defaults: Object.keys(catalog)
  // Off until the user turns them on: a bare bar is the starting point.
  readonly property var quiet: ["music", "awake", "night", "touch"]
  readonly property var order: BarOrder.normalize(Theme.settings.bar_order, defaults)
  readonly property var hidden: Array.isArray(Theme.settings.bar_hidden) ? Theme.settings.bar_hidden.filter(id => defaults.includes(id) || String(id).startsWith("widget:")) : quiet
  readonly property var visibleOrder: order.filter(id => !hidden.includes(id))

  function glyph(id) { return String.fromCodePoint(catalog[id].icon); }
  function move(id, to) { Theme.setting("bar_order", BarOrder.move(order, id, to)); }
  function toggle(id) { Theme.setting("bar_hidden", BarOrder.toggle(hidden, id)); }
  function shown(id) { return !hidden.includes(id); }
  function reset() {
    Theme.setting("bar_order", undefined);
    Theme.setting("bar_hidden", undefined);
  }
}
