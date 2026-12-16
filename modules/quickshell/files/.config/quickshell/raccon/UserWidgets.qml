pragma Singleton
import QtQuick
import QtQml.Models
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import "WidgetRules.js" as Rules

// Bar widgets the user describes in ~/.config/raccon/widgets/*.json. Their commands run with the
// user's own permissions, so nothing runs until widgets are allowed once. One process per widget
// serves every screen, and only while its piece is shown.
Singleton {
  id: root

  readonly property string folder: Quickshell.env("HOME") + "/.config/raccon/widgets"
  readonly property bool allowed: Theme.settings.user_widgets === true
  property var defs: ({})
  property var states: ({})
  readonly property var ids: Object.keys(defs).sort()

  function set(map, id, value) {
    const next = Object.assign({}, root[map]);
    if (value === undefined) delete next[id];
    else next[id] = value;
    root[map] = next;
  }

  function run(command) {
    if (root.allowed && command) Quickshell.execDetached(["sh", "-c", command]);
  }

  FolderListModel {
    id: files
    folder: "file://" + root.folder
    nameFilters: ["*.json"]
    showDirs: false
  }

  Instantiator {
    model: files
    delegate: Scope {
      id: widget
      required property string fileName
      required property string filePath
      readonly property string key: "widget:" + fileName.slice(0, -5)
      property var def: null
      property string lastError: ""
      readonly property bool active: root.allowed && def !== null && !def.error && BarPieces.shown(key)

      // A killed process only reports later, so a restart waits for its exit.
      property bool stale: false

      function start() { if (active && !command.running) command.running = true; }
      function restart() {
        if (!command.running) return start();
        stale = true;
        command.running = false;
      }
      // Deferred so the process already holds the new command.
      onDefChanged: Qt.callLater(restart)
      onActiveChanged: Qt.callLater(active ? start : restart)
      Component.onDestruction: { root.set("defs", key, undefined); root.set("states", key, undefined); }

      FileView {
        path: widget.filePath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
          widget.def = Rules.parse(text());
          root.set("defs", widget.key, widget.def);
        }
      }

      Process {
        id: command
        command: ["sh", "-c", widget.def && !widget.def.error ? widget.def.command : "true"]
        stdout: SplitParser { onRead: line => root.set("states", widget.key, Rules.output(line)) }
        stderr: SplitParser { onRead: line => widget.lastError = line }
        onExited: code => {
          if (widget.stale) {
            widget.stale = false;
            Qt.callLater(widget.start);
          } else if (code !== 0 && widget.active) {
            root.set("states", widget.key, { text: "!", tooltip: widget.lastError || "Exit code " + code });
          }
        }
      }

      Timer {
        interval: widget.def ? widget.def.interval * 1000 : 0
        running: widget.active && interval > 0
        repeat: true
        onTriggered: widget.start()
      }
    }
  }
}
