import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

// Session lock drawn by Quickshell: wallpaper, clock and a password field. Opt-in next to gtklock:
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

  SystemClock { id: clock; precision: SystemClock.Minutes }

  WlSessionLock {
    id: lockState

    WlSessionLockSurface {
      color: Theme.surface

      Image {
        anchors.fill: parent
        source: "file://" + root.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
      }
      Rectangle { anchors.fill: parent; color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.55) }

      Column {
        anchors.centerIn: parent
        spacing: 14

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: Qt.formatDateTime(clock.date, "HH:mm")
          color: Theme.on_surface
          font { family: Theme.fontDisplay; pixelSize: 112; weight: 800 }
        }
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
          color: Theme.on_surface_variant
          font { family: Theme.fontDisplay; pixelSize: 22; weight: 600 }
        }
        Item { width: 1; height: 18 }

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          width: 300; height: 46; radius: 23
          color: Theme.surface_container_highest
          border.width: 2
          border.color: root.message ? Theme.error : Theme.primary
          opacity: root.checking ? 0.6 : 1

          TextInput {
            id: input
            anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            echoMode: TextInput.Password
            passwordCharacter: "•"
            focus: true
            color: Theme.on_surface
            font { family: Theme.fontMono; pixelSize: 20 }
            enabled: !root.checking
            onTextChanged: { root.typed = text; if (text) root.message = ""; }
            onAccepted: root.submit()
            Component.onCompleted: forceActiveFocus()
            Connections { target: root; function onCleared() { input.text = ""; } }
          }
        }

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: root.checking ? "Checking" : root.message
          color: root.message ? Theme.error : Theme.on_surface_variant
          font { family: Theme.fontTag; pixelSize: 14 }
        }
      }
    }
  }
}
