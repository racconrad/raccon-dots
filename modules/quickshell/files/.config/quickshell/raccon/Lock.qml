import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

// Session lock drawn by Quickshell (see LockFace). Opt-in next to gtklock:
//   qs -c raccon ipc call raccon lock
// The password is checked by PAM with the same service gtklock uses, so whatever unlocks that unlocks this.
Scope {
  id: root

  property string typed: ""
  property string message: ""
  property bool checking: false
  signal cleared

  readonly property string background: Quickshell.env("HOME") + "/.cache/lock-wallpaper.png"

  function lock() {
    root.message = "";
    lockState.locked = true;
  }

  function submit() {
    if (root.typed === "" || root.checking) return;
    root.checking = true;
    pam.start();
  }

  PamContext {
    id: pam
    config: "gtklock"
    onPamMessage: if (responseRequired) respond(root.typed)
    onCompleted: result => {
      root.checking = false;
      if (result === PamResult.Success) {
        lockState.locked = false;
        root.typed = "";
      } else {
        root.message = "Wrong password";
        root.typed = "";
        root.cleared();
      }
    }
    onError: {
      root.checking = false;
      root.message = "Authentication is unavailable";
    }
  }

  WlSessionLock {
    id: lockState

    WlSessionLockSurface {
      color: Theme.surface
      LockFace { anchors.fill: parent; lock: root }
    }
  }
}
