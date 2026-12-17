import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "LauncherSearch.js" as Search

// A quick launcher in the middle of the screen, separate from the menu: apps, open windows, system
// actions, sums and unit conversions, ">" for a command, "/" for a path and the web as the last row.
PanelWindow {
  id: root
  signal closeRequested

  readonly property string home: Quickshell.env("HOME")
  readonly property string usagePath: (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/raccon/launcher-usage.json"
  property var usage: ({})
  property var windows: []
  property string query: ""
  property string armed: ""
  property bool closing: false
  property int current: 0

  readonly property var results: Search.build(query, {
    apps: DesktopEntries.applications.values, usage: usage, windows: windows, home: home,
    calculator: true, plugins: Plugins.launcherActions, web: Prefs.launcherWeb, engine: Prefs.launcherEngine, rows: Prefs.launcherRows
  })

  function dismiss() {
    if (closing) return;
    closing = true;
    closeTimer.start();
  }

  function activate(row) {
    if (!row) return;
    if (row.danger && armed !== row.title) { armed = row.title; return; }
    if (row.entry) {
      row.entry.execute();
      if (Prefs.launcherUsage) {
        const next = Object.assign({}, usage);
        next[row.entry.id] = (next[row.entry.id] || 0) + 1;
        usage = next;
        usageFile.setText(JSON.stringify(next) + "\n");
      }
    } else {
      Quickshell.execDetached(row.argv);
    }
    dismiss();
  }

  function move(step) {
    if (results.length) current = (current + step + results.length) % results.length;
    armed = "";
  }

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-launcher"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  Timer { id: closeTimer; interval: 180; onTriggered: root.closeRequested() }

  FileView {
    id: usageFile
    path: root.usagePath
    atomicWrites: true
    printErrors: false
    onLoaded: { try { root.usage = JSON.parse(text()); } catch (e) { root.usage = ({}); } }
  }

  // Asked once per opening; nothing runs while the launcher is closed.
  Process {
    running: Prefs.launcherWindows
    command: ["hyprctl", "clients", "-j"]
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          root.windows = JSON.parse(text).filter(c => c.mapped && !c.hidden && c.title)
            .map(c => ({ title: c.title, app: c.class, address: c.address }));
        } catch (e) { root.windows = []; }
      }
    }
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.45)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 180 } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 200 }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }
  Shortcut { sequence: "Escape"; onActivated: root.dismiss() }
  Shortcut { sequence: "Down"; onActivated: root.move(1) }
  Shortcut { sequence: "Up"; onActivated: root.move(-1) }
  Shortcut { sequence: "Tab"; onActivated: root.move(1) }
  Shortcut { sequence: "Ctrl+N"; onActivated: root.move(1) }
  Shortcut { sequence: "Ctrl+P"; onActivated: root.move(-1) }

  Rectangle {
    id: card
    width: 640; height: column.implicitHeight + 24
    x: (parent.width - width) / 2; y: parent.height * 0.18
    radius: 22; color: Theme.surface
    border { width: 1; color: Theme.outline_variant }
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 160 } }
    PopIn { target: card; from: 0.94; delay: 0 }

    Rectangle { z: -1; x: 6; y: 6; width: parent.width; height: parent.height; radius: parent.radius; color: Theme.tone("primary").shadow }
    MouseArea { anchors.fill: parent }

    Column {
      id: column
      x: 12; y: 12; width: parent.width - 24
      spacing: 8
      MenuSearch {
        id: box
        width: parent.width
        placeholder: "Search apps, windows, actions or type a sum…"
        Component.onCompleted: field.forceActiveFocus()
        onEdited: value => { root.query = value; root.current = 0; root.armed = ""; }
        onAccepted: root.activate(root.results[root.current])
      }
      Column {
        width: parent.width
        spacing: 2
        Repeater {
          model: root.results
          LauncherRow {
            width: parent.width
            selected: index === root.current
            armed: root.armed === modelData.title
            onClicked: { root.current = index; root.activate(modelData); }
          }
        }
        Text {
          visible: root.query !== "" && root.results.length === 0
          width: parent.width; height: 40; verticalAlignment: Text.AlignVCenter; leftPadding: 10
          text: "Nothing found"; color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 13 }
        }
      }
    }
  }
}
