import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// The system menu that sprouts from the bar's load capsule.
PopupWindow {
  id: root

  property Item source
  property bool opened: false
  property var stats: null
  readonly property var side: ({ bottom: Edges.Top, top: Edges.Bottom, left: Edges.Right, right: Edges.Left })[Theme.barPosition]
  // Rings and bars stay at zero until the menu is out, so they sweep in.
  property bool filled: false

  visible: opened || card.opacity > 0
  anchor.item: source
  anchor.edges: side
  anchor.gravity: side
  // Negative margins push the menu away from the capsule, clear of the bar.
  anchor.margins { top: -14; bottom: -14; left: -14; right: -14 }
  implicitWidth: 310 + Theme.shadowOffset
  implicitHeight: body.implicitHeight + 36 + Theme.shadowOffset
  color: "transparent"

  onOpenedChanged: { filled = false; if (opened) fill.restart(); }
  Timer { id: fill; interval: 120; onTriggered: root.filled = true }

  HyprlandFocusGrab {
    active: root.opened
    windows: [root, root.source?.QsWindow.window]
    onCleared: root.opened = false
  }

  Process {
    id: poll
    command: [Quickshell.env("HOME") + "/.local/bin/raccon-sys", "stats"]
    stdout: StdioCollector { onStreamFinished: { try { root.stats = JSON.parse(text); } catch (e) {} } }
  }
  Timer { interval: 2000; running: root.opened; repeat: true; triggeredOnStart: true; onTriggered: if (!poll.running) poll.running = true }

  Panel {
    id: card
    width: 310
    height: body.implicitHeight + 36
    focus: true
    Keys.onEscapePressed: root.opened = false
    opacity: root.opened ? 1 : 0
    scale: root.opened ? 1 : 0.6
    transformOrigin: ({ bottom: Item.Bottom, top: Item.Top, left: Item.Left, right: Item.Right })[Theme.barPosition]
    Behavior on opacity { enabled: Theme.animations; NumberAnimation { duration: Theme.motionBase } }
    Behavior on scale { enabled: Theme.animations; NumberAnimation { duration: Theme.motionSlap; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot } }

    Rectangle {
      x: Theme.panelRadius; y: -3
      width: parent.width - 2 * x; height: 6; radius: 3; antialiasing: true
      color: Theme.tertiary
    }

    SysMenuBody {
      id: body
      x: 18; y: 20
      width: parent.width - 36
      stats: root.stats
      filled: root.filled
      onLeaving: root.opened = false
    }
  }
}
