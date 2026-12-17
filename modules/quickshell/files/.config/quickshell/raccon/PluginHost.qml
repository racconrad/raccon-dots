import QtQuick
import Quickshell

// Loads the main file of every enabled plugin. A main file may be any QML object (a window, a Scope,
// an Item); if it declares `property var api` it receives the plugin's api right after creation,
// so use onApiChanged, not Component.onCompleted.
Instantiator {
  model: Plugins.mains

  delegate: QtObject {
    id: slot
    required property var modelData
    property var instance: null

    readonly property QtObject api: QtObject {
      readonly property string id: slot.modelData.id
      function setting(key) {
        const def = (Plugins.found[id]?.settings ?? []).find(s => s.key === key);
        return def ? Plugins.value(id, def) : undefined;
      }
      function run(argv) { if (Array.isArray(argv)) Quickshell.execDetached(argv); }
      function notify(title, body) { Quickshell.execDetached(["notify-send", "-a", id, String(title), String(body ?? "")]); }
    }

    Component.onCompleted: {
      const component = Qt.createComponent(modelData.url);
      if (component.status !== Component.Ready) {
        console.warn("Plugin " + modelData.id + " did not load: " + component.errorString());
        return;
      }
      instance = component.createObject(null);
      if (instance && "api" in instance) instance.api = api;
    }
    Component.onDestruction: if (instance) instance.destroy()
  }
}
