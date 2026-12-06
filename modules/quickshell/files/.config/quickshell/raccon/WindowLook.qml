pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "HyprLook.js" as HyprLook

// Window look chosen in the workshop, turned into ~/.config/hypr/workshop.lua and applied.
Singleton {
  id: root

  // What the shipped configuration uses; a slider shows it until the user moves it.
  readonly property var shipped: ({ gaps_in: 4, gaps_out: 8, border: 2, rounding: 0, blur: true, blur_size: 4, inactive_opacity: 1, shadow: true, anim: 1 })
  readonly property var values: Theme.settings.windows ?? ({})

  function get(key) { return values[key] ?? shipped[key]; }
  function set(key, value) {
    const next = Object.assign({}, values);
    next[key] = value;
    Theme.setting("windows", next);
    apply();
  }
  // Waits for a drag to settle before reloading the compositor.
  function apply() { settle.restart(); }

  Timer { id: settle; interval: 350; onTriggered: file.setText(HyprLook.lua(root.values)) }
  FileView {
    id: file
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/hypr/workshop.lua"
    preload: false
    atomicWrites: true
    onSaved: Quickshell.execDetached(["hyprctl", "reload"])
  }
}
