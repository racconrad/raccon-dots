pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "PluginRules.js" as Rules

// Plugins in ~/.config/raccon/plugins/<id>/plugin.json. Nothing of a plugin runs until it is switched on
// once in the workshop, because its commands and QML run with the user's own permissions.
Singleton {
  id: root

  readonly property string folder: Quickshell.env("HOME") + "/.config/raccon/plugins"
  property var found: ({})
  readonly property var ids: Object.keys(found).sort()
  readonly property var enabled: Array.isArray(Theme.settings.plugins_enabled) ? Theme.settings.plugins_enabled.filter(id => typeof id === "string") : []

  function on(id) { return enabled.includes(id) && found[id] !== undefined && !found[id].error; }
  function toggle(id) {
    Theme.setting("plugins_enabled", enabled.includes(id) ? enabled.filter(e => e !== id) : enabled.concat([id]));
  }
  function value(id, setting) {
    const stored = Theme.settings[Rules.settingKey(id, setting.key)];
    return stored === undefined || typeof stored !== typeof setting.default ? setting.default : stored;
  }
  function write(id, setting, next) { Theme.setting(Rules.settingKey(id, setting.key), next); }
  function reload() { scan.running = true; }

  readonly property var active: ids.filter(on)
  readonly property var launcherActions: [].concat(...active.map(id => found[id].launcher.map(a => Object.assign({ plugin: id }, a))))
  readonly property var visualizers: [].concat(...active.map(id => found[id].visualizers.map(v => ({ value: "plugin/" + id + "/" + v, text: v + " (" + id + ")" }))))
  readonly property var mains: active.filter(id => found[id].main !== "").map(id => ({ id: id, url: "file://" + folder + "/" + id + "/" + found[id].main }))

  Process {
    id: scan
    running: true
    command: ["sh", "-c", 'for f in "$1"/*/plugin.json; do [ -f "$f" ] || continue; d=$(dirname "$f"); printf "%s\\t%s\\n" "$(basename "$d")" "$(head -c 8192 "$f" | tr "\\n" " ")"; done', "sh", root.folder]
    stdout: StdioCollector {
      onStreamFinished: {
        const next = {};
        for (const line of text.split("\n")) {
          const tab = line.indexOf("\t");
          const id = line.slice(0, tab);
          if (tab > 0 && /^[\w.-]+$/.test(id)) next[id] = Rules.parse(line.slice(tab + 1));
        }
        root.found = next;
      }
    }
  }
}
