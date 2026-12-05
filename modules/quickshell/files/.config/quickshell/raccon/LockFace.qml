import QtQuick

// What the lock screen shows: one square full of effects floating over the tinted wallpaper.
Item {
  id: root

  required property var lock
  property bool denied: false
  property real settle: 0
  property real phase: 0
  property real energy: 0
  property real shake: 0

  // A wrong password is told by the burst; any other failure needs words.
  readonly property string fault: lock.message === "Wrong password" ? "" : lock.message

  // One shared loop drives every ambient movement.
  NumberAnimation on phase { from: 0; to: 1; duration: 48000; loops: Animation.Infinite; running: Theme.animations }
  NumberAnimation on settle { from: 0; to: 1; duration: 800; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
  // No fixed start: fast typing picks up from wherever the last pulse is.
  SequentialAnimation {
    id: kick
    NumberAnimation { target: root; property: "energy"; to: 1; duration: 140; easing.type: Easing.OutSine }
    NumberAnimation { target: root; property: "energy"; to: 0; duration: 760; easing.type: Easing.OutCubic }
  }

  LockWallpaper { anchors.fill: parent; fallback: root.lock.background }
  LockConfetti { anchors.fill: parent; phase: root.phase; opacity: 0.4 * Math.min(1, root.settle) }

  Item {
    id: box
    // The keypad takes the bottom of the screen, so the square shrinks into what is left.
    readonly property real room: keypad.open ? root.height - keypad.reach : root.height
    width: 360; height: 360
    x: (root.width - width) / 2 + root.shake
    y: room / 2 - height / 2
    scale: Math.min(root.width * 0.7 / width, room * (keypad.open ? 0.78 : 0.5) / height, 1.7)

    LockTile {
      anchors.fill: parent
      tone: "paper"; radii: [96, 18, 96, 18]
      settle: root.settle; spread: block.spread * 0.4; phase: root.phase; away: Qt.point(0, 1)
      LockRing {
        id: ring
        anchors.fill: parent
        size: block.size
        phase: root.phase; energy: root.energy; spread: block.spread
        count: input.text.length; checking: root.lock.checking
      }
      LockBlock {
        id: block
        anchors.centerIn: parent
        size: 118
        phase: root.phase; energy: root.energy
        count: input.text.length
        checking: root.lock.checking
      }
    }

    LockSparks { anchors.fill: parent; settle: root.settle; energy: root.energy }

    Text {
      anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 34 }
      text: root.fault
      color: Theme.error
      font { family: Theme.fontTag; pixelSize: 16 }
    }
  }

  SequentialAnimation {
    id: shakeAnim
    NumberAnimation { target: root; property: "shake"; to: -18; duration: 50 }
    NumberAnimation { target: root; property: "shake"; to: 18; duration: 80 }
    NumberAnimation { target: root; property: "shake"; to: -10; duration: 80 }
    NumberAnimation { target: root; property: "shake"; to: 0; duration: 70 }
  }

  Timer {
    id: clearTimer
    interval: 1100
    onTriggered: { input.text = ""; root.denied = false; }
  }

  Connections {
    target: root.lock
    function onCleared() {
      root.denied = true;
      block.disperse();
      shakeAnim.restart();
      clearTimer.restart();
    }
  }

  // Invisible: it only catches the keyboard. Echo stays hidden so the password is never drawn.
  TextInput {
    id: input
    property int typed: 0
    width: 1; height: 1; opacity: 0
    focus: true
    echoMode: TextInput.Password
    enabled: !root.lock.checking && !root.denied
    onTextChanged: {
      root.lock.typed = text;
      if (text) root.lock.message = "";
      if (text.length > typed) { kick.restart(); ring.hit(text.length); }
      typed = text.length;
    }
    onAccepted: root.lock.submit()
    Component.onCompleted: forceActiveFocus()
  }

  LockKeys { id: keypad; anchors.fill: parent; lock: root.lock; field: input }
}
