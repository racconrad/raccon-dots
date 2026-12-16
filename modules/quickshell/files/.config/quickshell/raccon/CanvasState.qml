pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Whether the infinite canvas is on for the focused workspace, read from the list raccon-canvas keeps.
Singleton {
  id: root

  readonly property string stateFile: Quickshell.env("XDG_RUNTIME_DIR") + "/raccon-canvas-off"
  readonly property int workspace: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
  property var off: []
  readonly property bool on: !off.includes(workspace)

  function toggle() {
    Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/raccon-canvas", "toggle"]);
    settle.restart();
  }

  onWorkspaceChanged: file.reload()
  // The file appears on first use; creating it keeps the watch valid before that.
  Component.onCompleted: Quickshell.execDetached(["touch", stateFile])

  FileView {
    id: file
    path: root.stateFile
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.off = text().split(/\s+/).filter(id => id).map(Number)
    onLoadFailed: root.off = []
  }

  Timer { id: settle; interval: 350; onTriggered: file.reload() }
}
