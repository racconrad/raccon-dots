import QtQuick
import Quickshell

// Draws one live background by name. Built-ins come first; any other valid name is a user scene
// from ~/.config/raccon/scenes. Unknown or broken scenes draw nothing.
Item {
  id: root

  property string kind: ""
  property bool running: true

  readonly property var builtin: ({ aurora: aurora, stars: stars, rain: rain })
  readonly property bool isBuiltin: builtin.hasOwnProperty(kind)
  readonly property bool user: kind !== "" && kind !== "ascii" && !isBuiltin && /^[\w.-]+$/.test(kind)

  Loader {
    anchors.fill: parent
    sourceComponent: root.isBuiltin ? root.builtin[root.kind] : null
  }

  Loader {
    anchors.fill: parent
    source: root.user ? "file://" + Quickshell.env("HOME") + "/.config/raccon/scenes/" + root.kind + ".qml" : ""
    onStatusChanged: if (status === Loader.Error) console.warn("SceneHost: broken user scene", root.kind)
  }

  Component { id: aurora; SceneAurora { running: root.running } }
  Component { id: stars; SceneStars { running: root.running } }
  Component { id: rain; SceneRain { running: root.running } }
}
