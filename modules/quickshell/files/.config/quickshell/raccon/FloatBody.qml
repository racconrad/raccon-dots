import QtQuick

// Holds the mosaic dialog; the tiles are the only surface.
Item {
  id: card
  property string title: ""
  property var choices: []
  property string armed: ""

  signal closeRequested
  signal actionTriggered(string action)

  implicitWidth: sessionView.width + 24
  implicitHeight: sessionView.height + 34
  width: implicitWidth
  height: implicitHeight

  property real pop: 0
  Component.onCompleted: popAnim.start()
  NumberAnimation { id: popAnim; target: card; property: "pop"; to: 1; duration: 480; easing.type: Easing.OutBack; easing.overshoot: 1.5 }
  opacity: Math.min(1, pop * 3)
  scale: 0.8 + 0.2 * pop

  FloatSession {
    id: sessionView
    x: 6; y: 14
    title: card.title
    choices: card.choices
    armed: card.armed
    onCloseRequested: card.closeRequested()
    onActionTriggered: a => card.actionTriggered(a)
  }
}
