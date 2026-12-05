import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

// Session lock drawn by Quickshell (see LockFace):
//   qs -c raccon ipc call raccon lock
// ~/.local/bin/lock uses it only after one successful unlock, so a broken PAM stack cannot lock anyone out.
Scope {
  id: root

  property string typed: ""
  property string message: ""
  property bool checking: false
  signal cleared
  readonly property bool locked: lockState.locked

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
    configDirectory: "pam"
    config: "raccon-lock"
    onPamMessage: if (responseRequired) respond(root.typed)
    onCompleted: result => {
      root.checking = false;
      if (result === PamResult.Success) {
        if (Theme.settings.lock_verified !== true) Theme.setting("lock_verified", true);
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
