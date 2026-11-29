import QtQuick
import Quickshell
import Quickshell.Wayland

// Floating mosaic dialog: session actions (lock, logout, suspend, reboot, power off) or display projection modes.
PanelWindow {
  id: root
  signal closeRequested

  property string kind: "session"

  readonly property var sessionChoices: [
    { action: "lock", title: "Lock", icon: "", tone: "tertiary", danger: false },
    { action: "suspend", title: "Suspend", icon: "", tone: "secondary", danger: true },
    { action: "logout", title: "Log out", icon: "", tone: "primary", danger: true },
    { action: "reboot", title: "Restart", icon: "", tone: "tertiary", danger: true },
    { action: "poweroff", title: "Shut down", icon: "", tone: "error", danger: true }
  ]
  readonly property var displayChoices: [
    { action: "laptop", title: "Laptop", icon: "", tone: "tertiary", danger: false },
    { action: "mirror", title: "Mirror", icon: "", tone: "secondary", danger: false },
    { action: "extend-right", title: "Right", icon: "", tone: "primary", danger: false },
    { action: "extend-left", title: "Left", icon: "", tone: "tertiary", danger: false },
    { action: "external", title: "External", icon: "", tone: "secondary", danger: false }
  ]

  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "raccon-float"
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

  property bool closing: false
  property bool leaving: false
  function dismiss(slow) {
    if (closing) return;
    closing = true;
    closeTimer.interval = slow ? 520 : 320;
    if (slow) leaveTimer.start(); else leaving = true;
    closeTimer.start();
  }
  Timer { id: closeTimer; onTriggered: root.closeRequested() }
  Timer { id: leaveTimer; interval: 200; onTriggered: root.leaving = true }

  // Same takeover as the wallpaper wall: a scrim over the live desktop, never a still, so animated wallpapers keep playing.
  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Theme.surface, 0.74)
    opacity: root.closing ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    NumberAnimation on opacity { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
  }
  MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

  Shortcut {
    sequence: "Escape"
    onActivated: {
      if (body.armed !== "") body.armed = "";
      else root.dismiss();
    }
  }
  Shortcut { sequence: "Ctrl+W"; onActivated: root.dismiss() }

  // The mosaic is slightly enlarged to hold the centre of the takeover.
  Item {
    anchors.centerIn: parent
    width: body.width; height: body.height
    scale: Math.min(1.25, root.height * 0.6 / body.height)
    opacity: root.leaving ? 0 : 1
    Behavior on opacity { NumberAnimation { duration: 260 } }

    FloatBody {
      id: body
      title: root.kind === "display" ? "DISPLAY" : "SESSION"
      choices: root.kind === "display" ? root.displayChoices : root.sessionChoices

      onCloseRequested: root.dismiss()
      onActionTriggered: action => {
        root.dismiss(true);
        const bin = Quickshell.env("HOME") + "/.local/bin/";
        if (root.kind === "display") Quickshell.execDetached([bin + "display-mode", action]);
        else if (action === "lock") Quickshell.execDetached([bin + "lock"]);
        else if (action === "logout") Quickshell.execDetached(["loginctl", "terminate-session", Quickshell.env("XDG_SESSION_ID")]);
        else Quickshell.execDetached(["systemctl", action]);
      }
    }
  }
}
