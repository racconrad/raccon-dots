import QtQuick
import QtQuick.Shapes
import Quickshell

// What the lock screen shows: a bandit-mask raccoon guarding a paper-collage desktop.
// Typing stamps chits, a wrong password makes the mask shake and the chits fall, a pause puts it to sleep.
Item {
  id: root

  required property var lock
  readonly property real u: Math.min(width, height)
  property bool denied: false
  property bool asleep: false
  property real shake: 0
  property real settle: 0

  readonly property string mood: lock.checking ? "scan" : denied ? "denied" : asleep ? "asleep" : input.text.length > 0 ? "typing" : "idle"
  readonly property string hint: lock.checking ? "sniffing…"
    : denied ? "nope. try again"
    : lock.message !== "" ? lock.message
    : asleep ? "shh… any key wakes me"
    : input.text.length > 0 ? "enter" : "type your password — i'm watching"

  SystemClock { id: clock; precision: SystemClock.Minutes }

  Image {
    anchors.fill: parent
    source: "file://" + root.lock.background
    fillMode: Image.PreserveAspectCrop
    asynchronous: true
  }
  Rectangle { anchors.fill: parent; color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.62) }

  // Time as a huge watermark, split by the cut-paper panels.
  Text {
    x: -root.u * 0.04; y: -root.u * 0.1
    rotation: -6
    lineHeight: 0.82
    text: Qt.formatDateTime(clock.date, "HH") + "\n" + Qt.formatDateTime(clock.date, "mm")
    color: Qt.alpha(Theme.primary, 0.13)
    font { family: Theme.fontDisplay; pixelSize: root.u * 0.62; weight: 900 }
  }

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
      fillColor: Qt.rgba(0, 0, 0, 0.28)
      strokeColor: Qt.alpha(Theme.tertiary, 0.55); strokeWidth: 3
      startX: root.width * 0.64; startY: 0
      PathLine { x: root.width; y: 0 }
      PathLine { x: root.width; y: root.height }
      PathLine { x: root.width * 0.42; y: root.height }
      PathLine { x: root.width * 0.64; y: 0 }
    }
  }

  LockTape { width: root.width * 1.4; x: -root.width * 0.2; y: root.height * 0.1; tilt: -6 }
  LockTape { width: root.width * 1.4; x: -root.width * 0.2; y: root.height * 0.9; tilt: 3; tint: Theme.primary; text: "ENTER TO UNLOCK  ✦  NO PEEKING  ✦  "; loopMs: 52000 }

  // Clock card, top right.
  Paper {
    x: root.width - width - root.u * 0.06; y: root.u * 0.1
    width: clockText.implicitWidth + 48; height: clockText.implicitHeight + dateText.implicitHeight + 28
    tilt: 3; radius: 18; shadowOffset: 7
    Column {
      anchors.centerIn: parent
      Text { id: clockText; text: Qt.formatDateTime(clock.date, "HH:mm"); color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 52; weight: 800 } }
      Text { id: dateText; anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "ddd d MMM").toUpperCase(); color: Theme.on_surface_variant; font { family: Theme.fontTag; pixelSize: 16; letterSpacing: 2 } }
    }
  }

  readonly property real maskW: Math.min(root.u * 0.92, root.width * 0.7)
  LockMask {
    id: mask
    width: root.maskW
    mood: root.mood
    keys: input.text.length
    x: (root.width - width) / 2 - root.width * 0.04 + root.shake
    y: -height + (root.height * 0.47 - height * 0.8 + height) * root.settle
  }

  // Slams in from the top when the screen locks.
  NumberAnimation on settle { from: 0; to: 1; duration: 700; easing.type: Easing.OutBack; easing.overshoot: 1.6 }

  Column {
    id: field
    x: root.width * 0.15; width: root.width * 0.7
    y: mask.y + mask.height + root.u * 0.05
    spacing: 14

    LockChits {
      id: chits
      width: parent.width
      count: input.text.length
    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.hint
      color: root.denied ? Theme.error : Theme.on_surface
      font { family: Theme.fontTag; pixelSize: Math.max(16, root.u * 0.026); letterSpacing: 1 }
    }
  }

  Rectangle {
    x: mask.x + mask.width * 0.62; y: mask.y - root.u * 0.02
    width: nope.implicitWidth + 36; height: nope.implicitHeight + 8; radius: 10
    color: Theme.error; border.width: 3; border.color: Theme.ink
    rotation: 9
    scale: root.denied ? 1 : 0
    opacity: root.denied ? 1 : 0
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 3 } }
    Behavior on opacity { NumberAnimation { duration: 120 } }
    Text { id: nope; anchors.centerIn: parent; text: "NOPE"; color: Theme.on_error_container; font { family: Theme.fontDisplay; pixelSize: root.u * 0.07; weight: 900 } }
  }

  // z z z while asleep.
  Repeater {
    model: 3
    Text {
      required property int index
      text: "z"
      visible: root.asleep
      color: Theme.on_surface_variant
      font { family: Theme.fontDisplay; pixelSize: root.u * (0.05 + index * 0.02); weight: 800 }
      x: mask.x + mask.width * (0.84 + index * 0.03)
      y: mask.y - root.u * 0.02
      SequentialAnimation on y {
        running: root.asleep && Theme.animations
        loops: Animation.Infinite
        PauseAnimation { duration: index * 500 }
        NumberAnimation { from: mask.y; to: mask.y - root.u * 0.2; duration: 1800; easing.type: Easing.OutQuad }
      }
    }
  }

  SequentialAnimation {
    id: shakeAnim
    NumberAnimation { target: root; property: "shake"; to: -28; duration: 50 }
    NumberAnimation { target: root; property: "shake"; to: 28; duration: 80 }
    NumberAnimation { target: root; property: "shake"; to: -18; duration: 80 }
    NumberAnimation { target: root; property: "shake"; to: 14; duration: 70 }
    NumberAnimation { target: root; property: "shake"; to: 0; duration: 60 }
  }

  Timer { id: sleepTimer; interval: 15000; running: true; onTriggered: root.asleep = true }
  Timer {
    id: clearTimer
    interval: 900
    onTriggered: { input.text = ""; chits.falling = false; root.denied = false; }
  }

  Connections {
    target: root.lock
    function onCleared() {
      root.denied = true;
      chits.falling = true;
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
    enabled: !root.lock.checking && !root.denied
    onTextChanged: { root.lock.typed = text; if (text) root.lock.message = ""; root.asleep = false; sleepTimer.restart(); }
    onAccepted: root.lock.submit()
    Component.onCompleted: forceActiveFocus()
  }
}
