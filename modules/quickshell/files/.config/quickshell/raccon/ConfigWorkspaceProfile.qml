import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ConfigRow {
  id: root

  readonly property string script: Quickshell.env("HOME") + "/.local/bin/raccon-workspace-profile"
  readonly property int workspace: CanvasState.workspace
  property var profiles: ({})
  property string error: ""
  property string currentWallpaper: ""
  readonly property var profile: profiles[String(workspace)] ?? ({})
  readonly property string wallpaper: profile.wallpaper ?? ""
  readonly property string canvas: profile.canvas === true ? "on" : profile.canvas === false ? "off" : "inherit"

  label: "Workspace " + workspace + " profile"
  icon: String.fromCodePoint(0xf06e4)
  state_: error || (wallpaper ? wallpaper.split("/").pop() : "Global wallpaper")
  stacked: true
  clickable: false
  on: profiles[String(workspace)] !== undefined
  onWorkspaceChanged: error = ""

  function run(args) {
    if (updateProcess.running) return;
    error = "";
    updateProcess.command = [script].concat(args);
    updateProcess.running = true;
  }

  FileView {
    id: file
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/raccon/workspace-profiles.json"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      try { root.profiles = JSON.parse(text()); }
      catch (e) { root.error = "Cannot read workspace profiles"; }
    }
    onLoadFailed: root.profiles = ({})
  }

  Process {
    id: updateProcess
    stderr: StdioCollector { onStreamFinished: if (text.trim()) root.error = text.trim() }
    onExited: (code, status) => {
      if (code !== 0 && !root.error) root.error = "Profile update failed";
      file.reload();
    }
  }

  Column {
    width: parent.width
    spacing: 6

    ConfigChoice {
      width: parent.width
      stretch: true
      enabled: !updateProcess.running
      current: root.canvas
      options: [{value: "on", label: "Canvas on"}, {value: "off", label: "Off"}, {value: "inherit", label: "Inherit"}]
      onPicked: value => root.run(["set", String(root.workspace), "--canvas", value])
    }
    RowLayout {
      width: parent.width
      spacing: 4
      MenuButton {
        Layout.fillWidth: true
        text: "Use current wallpaper"
        enabled: !updateProcess.running && root.currentWallpaper.length > 0
        onClicked: root.run(["set", String(root.workspace), "--wallpaper", root.currentWallpaper])
      }
      MenuButton {
        text: "Global"
        hint: "Use the global wallpaper on this workspace"
        enabled: !updateProcess.running && root.wallpaper.length > 0
        onClicked: root.run(["set", String(root.workspace), "--wallpaper", ""])
      }
      MenuButton {
        text: "Clear"
        hint: "Clear this workspace profile"
        enabled: !updateProcess.running && root.on
        onClicked: root.run(["clear", String(root.workspace)])
      }
    }
    FileView {
      id: current
      path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/current-wallpaper"
      watchChanges: true
      printErrors: false
      onFileChanged: reload()
      onLoaded: root.currentWallpaper = text().trim()
      onLoadFailed: root.currentWallpaper = ""
    }
  }
}
