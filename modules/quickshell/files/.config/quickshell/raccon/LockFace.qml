import QtQuick

// What the lock screen shows: one block over the wallpaper. Typing marks one cell per key.
Item {
  id: root

  required property var lock
  property bool denied: false
  property real settle: 0
  property real shake: 0

  // A wrong password is told by the red block; any other failure needs words.
  readonly property string fault: lock.message === "Wrong password" ? "" : lock.message

  NumberAnimation on settle { from: 0; to: 1; duration: 600; easing.type: Easing.OutCubic }

  LockWallpaper { anchors.fill: parent; fallback: root.lock.background }

  LockClock {
    visible: Prefs.lockClock
    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: root.height * 0.07 }
  }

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
      settle: root.settle
      LockBlock {
        id: block
        anchors.centerIn: parent
        size: 150
        count: input.text.length
        checking: root.lock.checking
        denied: root.denied
        granted: root.lock.granted
      }
    }

    Text {
      anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 34 }
      text: root.fault
      color: Theme.error
      font { family: Theme.fontTag; pixelSize: 16 }
    }
  }

  SequentialAnimation {
    id: shakeAnim
    NumberAnimation { target: root; property: "shake"; to: -14; duration: 50 }
    NumberAnimation { target: root; property: "shake"; to: 14; duration: 70 }
    NumberAnimation { target: root; property: "shake"; to: -7; duration: 70 }
    NumberAnimation { target: root; property: "shake"; to: 0; duration: 60 }
  }

  Timer {
    id: clearTimer
    interval: 1200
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
    width: 1; height: 1; opacity: 0
    focus: true
    echoMode: TextInput.Password
    enabled: !root.lock.checking && !root.denied && !root.lock.granted
    onTextChanged: {
      root.lock.typed = text;
      if (text) root.lock.message = "";
    }
    onAccepted: root.lock.submit()
    Component.onCompleted: forceActiveFocus()
  }

  LockKeys { id: keypad; anchors.fill: parent; lock: root.lock; field: input }

  LockPower {
    visible: Prefs.lockPower
    anchors { left: parent.left; bottom: parent.bottom; margins: 20 }
  }
}
