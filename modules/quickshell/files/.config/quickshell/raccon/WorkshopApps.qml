import QtQuick
import Quickshell
import Quickshell.Io

// Writes ~/.config/raccon/apps.json, which raccon-open reads every time it opens something.
Grid {
  id: root
  columns: 2
  spacing: 14
  property var installed: []
  property var apps: ({})
  readonly property var roles: [
    { key: "terminal", title: "TERMINAL", names: ["kitty", "alacritty", "foot", "ghostty"] },
    { key: "browser", title: "BROWSER", names: ["firefox", "brave", "chromium", "librewolf", "zen-browser", "vivaldi"] },
    { key: "filemanager", title: "FILES", names: ["nautilus", "dolphin", "thunar", "nemo"] },
    { key: "launcher", title: "LAUNCHER", names: ["desktop-menu", "fuzzel", "rofi"] }
  ]

  function choose(key, value) {
    const next = Object.assign({}, root.apps);
    next[key] = value;
    root.apps = next;
    file.setText(JSON.stringify(next, null, 2) + "\n");
  }

  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.config/raccon/apps.json"
    blockLoading: true
    printErrors: false
    atomicWrites: true
    onLoaded: { try { root.apps = JSON.parse(text()); } catch (_) {} }
  }

  Process {
    running: true
    command: ["sh", "-c", 'for c in "$@"; do command -v "$c" >/dev/null && echo "$c"; done', "sh"].concat(root.roles.reduce((all, r) => all.concat(r.names), []))
    // The Raccon menu lives in ~/.local/bin and is always offered.
    stdout: StdioCollector { onStreamFinished: root.installed = text.trim().split("\n").concat("desktop-menu") }
  }

  Repeater {
    model: root.roles
    WorkshopCard {
      id: card
      required property var modelData
      required property int index
      width: (root.width - root.spacing) / 2
      title: modelData.title
      tone: ["primary", "secondary", "tertiary"][index % 3]
      WorkshopChoice {
        width: parent.width
        options: [{ value: undefined, text: "Default" }].concat(card.modelData.names.filter(n => root.installed.includes(n)).map(n => ({ value: n, text: n === "desktop-menu" ? "Raccon menu" : n })))
        value: root.apps[card.modelData.key]
        onPicked: v => root.choose(card.modelData.key, v)
      }
    }
  }
}
