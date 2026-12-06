import QtQuick

// A fat track with a tilted paper knob; drag it or use the left and right arrows.
Item {
  id: root

  property string label: ""
  property real from: 0
  property real to: 100
  property real step: 1
  property real value: 0
  property string suffix: ""
  signal moved(real value)

  readonly property real ratio: Math.max(0, Math.min(1, (value - from) / (to - from)))

  function pick(wanted) {
    const snapped = Math.round((Math.max(from, Math.min(to, wanted)) - from) / step) * step + from;
    const next = Math.round(snapped * 100) / 100;
    if (next !== value) moved(next);
  }

  implicitHeight: 44
  activeFocusOnTab: true
  Keys.onLeftPressed: pick(value - step)
  Keys.onRightPressed: pick(value + step)
  Accessible.role: Accessible.Slider
  Accessible.name: label

  Text { text: root.label; color: Theme.on_surface; font { family: Theme.fontDisplay; pixelSize: 14; weight: 800 } }
  Text { anchors.right: parent.right; text: root.value + root.suffix; color: Theme.primary; font { family: Theme.fontMono; pixelSize: 12; bold: true } }

  Rectangle {
    y: 25; width: parent.width; height: 12; radius: 6; antialiasing: true
    color: Theme.surface_container_highest
    Rectangle { width: Math.max(height, parent.width * root.ratio); height: parent.height; radius: 6; antialiasing: true; color: Theme.primary_container }
  }
  Rectangle {
    x: root.ratio * (root.width - width); y: 20
    width: 18; height: 22; rotation: 8; antialiasing: true
    topLeftRadius: 8; bottomRightRadius: 8; topRightRadius: 2; bottomLeftRadius: 2
    color: Theme.primary
    border.width: root.activeFocus ? 3 : 0; border.color: Theme.on_surface
    scale: area.pressed ? 1.2 : 1
    Behavior on scale { NumberAnimation { duration: Theme.motionFast } }
  }
  MouseArea {
    id: area
    y: 14; width: parent.width; height: 30
    preventStealing: true
    cursorShape: Qt.PointingHandCursor
    onPressed: mouse => { root.forceActiveFocus(); root.pick(root.from + mouse.x / width * (root.to - root.from)); }
    onPositionChanged: mouse => root.pick(root.from + mouse.x / width * (root.to - root.from))
  }
}
