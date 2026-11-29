import QtQuick

// Entrance for a delegate, one signature per widget. The target starts hidden and lands after `delay`.
//   pop      scales up with a bounce
//   elastic  scales up from a smaller size
//   drop     settles down from above with a slight tilt
//   fly      slides in from (dx, dy) with a slight tilt
//   flip     turns around its vertical axis like a dealt card
// Animate the delegate root only; hover and press scale belong on an inner item.
SequentialAnimation {
  id: root
  property Item target
  property int delay: 0
  property real from: 0.6
  property string mode: "pop"
  property real dx: 0
  property real dy: 0
  property real spin: 0
  property real progress: 0

  property QtObject shift: Translate {}
  property QtObject turn: Rotation {}

  function apply(k) {
    if (!target) return;
    const rest = 1 - k;
    target.opacity = Math.min(1, k * 5);
    target.scale = from + (1 - from) * k;
    shift.x = dx * rest;
    shift.y = dy * rest;
    turn.angle = spin * rest;
  }
  onProgressChanged: apply(progress)

  Component.onCompleted: {
    if (!target) return;
    turn.origin.x = target.width / 2;
    turn.origin.y = target.height / 2;
    turn.axis = mode === "flip" ? Qt.vector3d(0, 1, 0) : Qt.vector3d(0, 0, 1);
    target.transform = [shift, turn];
    apply(0);
    restart();
  }

  PauseAnimation { duration: root.delay }
  NumberAnimation {
    target: root; property: "progress"; from: 0; to: 1
    duration: root.mode === "drop" ? 520 : 400
    easing.type: root.mode === "drop" ? Easing.OutCubic : Easing.OutBack
    easing.overshoot: 1.2
  }
}
