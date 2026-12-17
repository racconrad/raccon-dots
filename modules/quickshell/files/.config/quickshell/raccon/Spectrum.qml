import QtQuick
import Quickshell
import Quickshell.Io

// Music indicator. The audio comes from the menu provider as 12 bands; the style (a built-in or a file in
// ~/.config/raccon/visualizers) only draws them. A style gets `values` (0 to 1), `colors`, `barWidth`,
// `active` and its own height.
Item {
  id: root
  property bool active: false
  property var bands: []
  readonly property int cap: 24
  readonly property var values: Array.from({ length: Prefs.vizBands }, (_, i) =>
    Theme.animations ? Math.max(0, Math.min(1, ((bands[Math.floor(i * 12 / Prefs.vizBands)] ?? 4) - 4) / 20)) : 0)
  readonly property var colors: ({
    mixed: [Theme.primary, Theme.secondary, Theme.tertiary], primary: [Theme.primary], secondary: [Theme.secondary],
    tertiary: [Theme.tertiary], text: [Theme.on_surface]
  })[Prefs.vizTone]
  readonly property var builtin: ({ bars: bars, mirror: mirror, dots: dots, beam: beam, pulse: pulse })
  // plugin/<id>/<name> is a style shipped by an enabled plugin; anything else is a file of the user's own.
  readonly property var plugged: /^plugin\/([\w.-]+)\/([\w.-]+)$/.exec(Prefs.vizStyle)
  readonly property string styleFile: Quickshell.env("HOME") + "/.config/raccon/" + (plugged && Plugins.on(plugged[1])
    ? "plugins/" + plugged[1] + "/visualizers/" + plugged[2] : "visualizers/" + (plugged ? "none" : Prefs.vizStyle)) + ".qml"
  readonly property bool user: !builtin.hasOwnProperty(Prefs.vizStyle)

  height: cap
  implicitWidth: style.item ? style.item.implicitWidth : 0
  opacity: root.active ? 1 : 0.45
  Behavior on opacity { enabled: Theme.animations; NumberAnimation { duration: Theme.motionFast } }

  Process {
    running: root.active
    command: [Quickshell.env("HOME") + "/.local/bin/desktop-menu", "music-viz"]
    stdout: SplitParser {
      onRead: line => {
        try {
          const v = JSON.parse(line);
          root.bands = Array.from({length: 12}, (_, i) => v["b" + i] ?? 4);
        } catch (e) {}
      }
    }
  }

  Loader {
    id: style
    height: parent.height
    sourceComponent: root.user ? null : root.builtin[Prefs.vizStyle]
    source: root.user ? "file://" + root.styleFile : ""
    onStatusChanged: if (status === Loader.Error) console.warn("Spectrum: broken user style", Prefs.vizStyle)
    onLoaded: item.height = Qt.binding(() => root.height)
  }
  Binding { target: style.item; property: "values"; value: root.values; when: style.item }
  Binding { target: style.item; property: "colors"; value: root.colors; when: style.item }
  Binding { target: style.item; property: "barWidth"; value: Prefs.vizWidth; when: style.item }
  Binding { target: style.item; property: "active"; value: root.active; when: style.item }

  Component { id: bars; VizBars {} }
  Component { id: mirror; VizMirror {} }
  Component { id: dots; VizDots {} }
  Component { id: beam; VizBeam {} }
  Component { id: pulse; VizPulse {} }
}
